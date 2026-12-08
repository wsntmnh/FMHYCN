# -*- coding: utf-8 -*-
import re, json, os, sys, datetime
sys.path.insert(0, os.path.dirname(__file__))
import i18n

WIKI = os.environ.get('FMHY_WIKI', os.path.join(os.path.dirname(__file__), '..', 'wiki'))
OUT = os.path.join(os.path.dirname(__file__), '..', 'FMHYCN', 'fmhy.json')

SKIP = {'Home', 'Stream-Site-Grading', 'FMHY‐Notes.md'}

LINK = re.compile(r'\[([^\]]+)\]\((http[^)\s]+)\)')

def clean(t):
    t = t.replace('**', '').replace('&amp;', '&')
    for ch in '\u2060\u200b\ufeff':
        t = t.replace(ch, '')
    t = re.sub(r'\s{2,}', ' ', t)
    t = t.strip(' *,')
    return t.strip()

ANCILLARY = {'discord','telegram','subreddit','github','status','mirrors','mirror','wiki','blog',
             'matrix','irc','reddit','notes','backup','beta','fork','forks','fediverse','x','twitter',
             'instagram','youtube','forum','invite','patreon','donate','site','index','list','sheet','guide'}

def _strip_marks(t):
    for ch in '\U0001F31F\u2b50\u21aa':
        t = t.replace(ch, '')
    return t.strip()

def parse_line(line):
    raw = line.strip()
    if not re.match(r'\*+|\d+\.', raw):
        return None
    stars = '\U0001F31F' in raw
    verified = '\u2b50' in raw and not stars
    backup = '\u21aa' in raw
    raw = re.sub(r'^\*+\s*', '', raw)
    raw = re.sub(r'^\d+\.\s*', '', raw)
    raw = _strip_marks(raw)

    # 找到链接之外、顶层的 " - "（说明分隔符）
    depth = 0
    cut = -1
    for i in range(len(raw) - 2):
        c = raw[i]
        if c in '[(': depth += 1
        elif c in '])': depth = max(0, depth - 1)
        elif depth == 0 and raw[i:i+3] == ' - ':
            cut = i
            break
    head = raw if cut < 0 else raw[:cut]
    desc = '' if cut < 0 else raw[cut+3:]

    links = [(clean(m.group(1)), m.group(2)) for m in LINK.finditer(head)]
    if not links:
        # 说明里带链接的条目，名字可能没有链接
        links = [(clean(m.group(1)), m.group(2)) for m in LINK.finditer(raw)]
        if not links:
            return None
    name_i = None
    for idx, (label, url) in enumerate(links):
        if not re.fullmatch(r'\d+', label) and len(label) <= 60:
            name_i = idx
            break
    if name_i is None:
        return None
    name, url = links[name_i]
    if name.lower().startswith('back to') or 'wiki index' in name.lower():
        return None

    alts, extras = [], []
    for label, lurl in links[name_i + 1:]:
        if lurl == url:
            continue
        if re.fullmatch(r'\d+', label) or label.lower() not in ANCILLARY:
            if len(alts) < 3:
                alts.append(lurl)
        elif len(extras) < 4:
            extras.append({'label': i18n.zh(label) if label.lower() in ('mirrors','status','wiki') else label,
                           'url': lurl})

    desc = clean(LINK.sub('', desc)).strip(' /,-')
    desc = re.sub(r'\s*\*\*', '', desc)

    specs = []
    if desc and '/' in desc:
        parts = [x.strip() for x in re.split(r'\s*/\s*', desc) if x.strip()]
        if 1 < len(parts) <= 9 and all(x.lower() in i18n.TERMS for x in parts):
            specs = [i18n.zh(x) for x in parts]

    return {'n': clean(name), 'u': url, 'd': desc, 's': specs,
            'a': alts, 'x': extras, 'star': stars, 'ver': verified, 'b': backup}

def build():
    pages = []
    for fname in sorted(os.listdir(WIKI)):
        if not fname.endswith('.md'):
            continue
        key = fname[:-3]
        if key not in i18n.PAGES or key in SKIP:
            continue
        emoji, title, intro = i18n.PAGES[key]
        groups, cur_group, cur_sec = [], None, None
        seen = 0
        for line in open(os.path.join(WIKI, fname), encoding='utf-8'):
            line = line.rstrip('\n')
            st = line.strip()
            if st.startswith('# ') and not st.startswith('## '):
                t = st[2:].strip()
                if 'Back to Wiki' in t or t.startswith('📚') or t.startswith('🔒') and '(' in t:
                    continue
                t = LINK.sub(r'\1', t)
                t = _strip_marks(t.lstrip('\u25ba\u25b7 '))
                cur_group = {'t': i18n.zh(t), 'raw': clean(t), 'secs': []}
                groups.append(cur_group)
                cur_sec = None
            elif st.startswith('## '):
                t = st[3:].strip()
                if cur_group is None:
                    cur_group = {'t': '主要内容', 'raw': 'Main', 'secs': []}
                    groups.append(cur_group)
                t = re.sub(r'^[▷►]\s*', '', t)
                t = LINK.sub(r'\1', t)
                t = _strip_marks(t.lstrip('\u25ba\u25b7 '))
                cur_sec = {'t': i18n.zh(t), 'raw': clean(t), 'note': '', 'items': []}
                cur_group['secs'].append(cur_sec)
            elif st.startswith('### '):
                continue
            elif st.startswith('*') or re.match(r'\d+\.', st):
                if 'Note' in st and st.startswith('* **Note**') and cur_sec is not None:
                    cur_sec['note'] = clean(LINK.sub(r'\1', st.replace('* **Note** - ', '')))  # 保留英文原文提示
                    continue
                item = parse_line(line)
                if item and cur_sec is None and cur_group is not None:
                    cur_sec = {'t': cur_group['t'], 'raw': cur_group['raw'], 'note': '', 'items': []}
                    cur_group['secs'].append(cur_sec)
                if item and cur_sec is not None:
                    # 合并重复
                    cur_sec['items'].append(item)
                    seen += 1
        groups = [g for g in groups if any(s['items'] for s in g['secs'])]
        for g in groups:
            g['secs'] = [s for s in g['secs'] if s['items']]
        pages.append({'id': key, 'icon': emoji, 'title': title, 'intro': intro,
                      'groups': groups, 'count': sum(len(s['items']) for g in groups for s in g['secs'])})
    data = {'updated': datetime.date.today().isoformat(),
            'pages': [p for p in pages if p['count'] > 0]}
    return data

if __name__ == '__main__':
    d = build()
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    json.dump(d, open(OUT, 'w'), ensure_ascii=False, separators=(',', ':'))
    total = sum(p['count'] for p in d['pages'])
    print('pages', len(d['pages']), 'entries', total, 'size', round(os.path.getsize(OUT)/1024/1024, 2), 'MB')
    for p in d['pages'][:5]:
        print(p['title'], p['count'], len(p['groups']))
