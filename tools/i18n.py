# -*- coding: utf-8 -*-
"""FMHY 标题/规格词条的中文化词典。人工整理，按整词匹配，不做机器翻译。"""
import re

PAGES = {
    "Adblock":            ("🛡️", "广告拦截与隐私", "去广告、隐私加固、VPN、代理、杀毒"),
    "Artificial-Intelligence": ("🤖", "人工智能", "对话机器人、文本/图片/视频生成、AI 工具"),
    "Streaming":          ("🎬", "影视 / 剧集 / 动画", "在线观看、下载、种子"),
    "Music":              ("🎵", "音乐 / 播客 / 电台", "在线收听、下载、音频工具"),
    "Gaming":             ("🎮", "游戏 / 模拟器", "游戏下载、ROM、模拟器与工具"),
    "Reading":            ("📗", "电子书 / 漫画 / 轻小说", "书库、漫画、论文、教材"),
    "Downloading":        ("💾", "下载", "软件站、直链、网盘解析、Usenet"),
    "Torrenting":         ("🌀", "种子下载", "站点、追踪器、客户端、自动化"),
    "Educational":        ("🧠", "学习与教育", "课程、公开课、语言、考试、科普"),
    "Mobile":             ("📱", "安卓 / iOS", "应用商店、APK、越狱、侧载"),
    "Linux":              ("🐧", "Linux / macOS", "发行版、终端、桌面、工具"),
    "Non-Eng":            ("🌏", "非英语资源", "各国本地化站点"),
    "Misc":               ("📂", "生活与其他", "地图、健康、职业、购物、杂项"),
    "Backups":            ("🔒", "备用站点", "官方备用域名与镜像"),
    "Stream-Site-Grading":("📊", "影视站评分", "各站点画质、字幕、广告实测"),
    "FMHY-Discord":       ("💬", "社区", "Discord、交流群"),
    "FMHY‐Notes.md":      ("📝", "说明与常见问题", "使用说明、答疑"),
    "Storage":            ("☁️", "网盘与存储", "网盘、图床、文件托管"),
    "Home":               ("🏠", "首页", "目录"),
}

# 长词优先匹配
TERMS = {
    # 通用
    "streaming":"流媒体","stream":"在线播放","sites":"站","site":"站","tools":"工具","tool":"工具",
    "apps":"应用","app":"应用","android":"安卓","ios":"iOS","linux":"Linux","mac":"Mac",
    "privacy":"隐私","security":"安全","adblocking":"广告拦截","adblock":"广告拦截",
    "tracking":"追踪","ai":"AI","video":"视频","tv":"电视","radio":"电台","browser":"浏览器",
    "image":"图片","download":"下载","downloading":"下载","downloads":"下载","educational":"教育",
    "manga":"漫画","maps":"地图","media":"媒体","data":"数据","server":"服务器","servers":"服务器",
    "game":"游戏","games":"游戏","free":"免费","health":"健康","live":"直播","databases":"数据库",
    "proxy":"代理","software":"软件","learning":"学习","multi":"多","languages":"语言",
    "gaming":"游戏","books":"书","book":"书","internet":"互联网","players":"播放器","player":"播放器",
    "recommendations":"推荐","recommendation":"推荐","torrent":"种子","torrenting":"种子下载",
    "clients":"客户端","client":"客户端","science":"科学","history":"历史","tech":"科技",
    "emulators":"模拟器","emulator":"模拟器","sports":"体育","news":"新闻","aggregators":"聚合站",
    "aggregator":"聚合站","apks":"APK","apk":"APK","readers":"阅读器","reader":"阅读器",
    "youtube":"YouTube","ripping":"抓取","guides":"指南","guide":"指南","chatbots":"聊天机器人",
    "chatbot":"聊天机器人","model":"模型","generation":"生成","text":"文本","benchmarks":"基准测试",
    "managers":"管理器","manager":"管理器","language":"语言","japanese":"日语","roms":"ROM","rom":"ROM",
    "resources":"资源","podcasts":"播客","podcast":"播客","system":"系统","productivity":"效率",
    "file":"文件","channels":"频道","channel":"频道","relaxation":"放松","genre":"类型",
    "specific":"特定","specialty":"专业","dns":"DNS","providers":"服务商","provider":"服务商",
    "web":"网页","anti":"反","censorship":"审查","local":"本地","frontends":"前端","frontend":"前端",
    "self":"自","coding":"编程","voice":"语音","foss":"开源","directories":"目录","directory":"目录",
    "downloaders":"下载器","downloader":"下载器","art":"艺术","galleries":"画廊","gallery":"画廊",
    "collections":"合集","collection":"合集","virtual":"虚拟","math":"数学","engineering":"工程",
    "geography":"地理","editing":"编辑","chess":"国际象棋","dungeons":"地下城","dragons":"龙",
    "english":"英语","korean":"韩语","chinese":"中文","german":"德语","programming":"编程",
    "development":"开发","exam":"考试","prep":"备考","research":"研究","calculators":"计算器",
    "special":"特殊","interest":"兴趣","indie":"独立","retro":"复古","emulation":"模拟",
    "movies":"电影","movie":"电影","comics":"漫画","comic":"漫画","calendars":"日历","calendar":"日历",
    "customization":"定制","random":"随机","discovery":"发现","weather":"天气","physical":"实体",
    "remote":"远程","jobs":"工作","job":"工作","cameras":"相机","cameras & equipment":"相机与器材",
    "cameras-and-equipment":"相机与器材","equipment":"器材","audiobooks":"有声书","audiobook":"有声书",
    "time":"时间","social":"社交","sms":"短信","root":"Root","soundtracks":"原声","curated":"精选",
    "sheet":"表格","sheets":"表格","editors":"编辑器","editor":"编辑器","light":"轻量","novels":"小说",
    "novel":"小说","ads":"广告","public":"公有","domain":"领域","ebook":"电子书","ebooks":"电子书",
    "documents":"文档","document":"文档","lists":"清单","list":"清单","dedicated":"专用","iptv":"IPTV",
    "filters":"规则","filter":"规则","antivirus":"杀毒","sandboxes":"沙盒","sandbox":"沙盒",
    "vms":"虚拟机","vm":"虚拟机","online":"在线","scanners":"扫描器","network":"网络",
    "password":"密码","2fa":"两步验证","encrypted":"加密","messengers":"通讯","messenger":"通讯",
    "email":"邮箱","breach":"泄露","monitoring":"监控","fingerprinting":"指纹","engines":"引擎",
    "official":"官方","multiple":"多","hosting":"托管","roleplaying":"角色扮演","grammar":"语法",
    "check":"检查","restoration":"修复","speech":"语音","change":"变声","clone":"克隆","removal":"去除",
    "separation":"分离","agents":"智能体","agent":"智能体","weights":"权重","prompts":"提示词",
    "freeware":"免费软件","usenet":"Usenet","indexers":"索引站","indexer":"索引站","debrid":"网盘解析",
    "leeches":"离线下载","irc":"IRC","documentaries":"纪录片","documentary":"纪录片","courses":"课程",
    "course":"课程","tours":"导览","physics":"物理","chemistry":"化学","periodic":"元素","tables":"表",
    "table":"表","biology":"生物","med":"医学","school":"学校","space":"太空","astronomy":"天文",
    "spacecraft":"航天器","aerospace":"航空航天","rocketry":"火箭","drones":"无人机","simulators":"模拟器",
    "military":"军事","conflict":"冲突","mythology":"神话","folklore":"民俗","humanities":"人文",
    "world":"世界","sociology":"社会学","vexillology":"旗帜学","flags":"旗帜","economics":"经济",
    "philosophy":"哲学","skills":"技能","hobbies":"爱好","diy":"DIY","survival":"生存",
    "preparedness":"应急","go":"围棋","baduk":"围棋","weiqi":"围棋","lego":"乐高","exchange":"交换",
    "cantonese":"粤语","european":"欧洲","south":"南","asian":"亚洲","sign":"手语","constructed":"人造",
    "developer":"开发者","computer":"计算机","structures":"结构","ui":"UI","ux":"UX",
    "cybersecurity":"网络安全","ml":"机器学习","sat":"SAT","testing":"测试","india":"印度","study":"学习",
    "flashcards":"记忆卡","dictionaries":"词典","thesaurus":"同义词","encyclopedias":"百科",
    "wikipedia":"维基","current":"当前","status":"状态","closed":"关闭","repacks":"重打包",
    "reality":"VR","abandonware":"怀旧软件","decomps":"反编译","ports":"移植","port":"移植",
    "remakes":"重制","recreations":"复刻","revival":"复兴","projects":"项目","project":"项目",
    "nintendo":"任天堂","playstation":"PlayStation","puzzle":"益智","minesweeper":"扫雷",
    "crosswords":"填字","word":"文字","tabletop":"桌面","card":"卡牌","unblocked":"免登录",
    "party":"派对","multiplayer":"多人","minecraft":"我的世界","adventures":"冒险","shooter":"射击",
    "platformer":"平台跳跃","racing":"赛车","driving":"驾驶","simulation":"模拟","rpgs":"RPG",
    "strategy":"策略","incremental":"放置","idle":"放置","trivia":"问答","guessing":"猜谜",
    "rhythm":"音游","tetris":"俄罗斯方块","beginners":"入门","artificial":"人工","intelligence":"智能",
    "non":"非","miscellaneous":"杂项","changelog":"更新日志","backups":"备份","backup":"备份",
    "discord":"Discord","more":"更多","sections":"分区","section":"分区","cli":"CLI","cheat":"速查",
    "communities":"社区","community":"社区","distros":"发行版","distro":"发行版","selfhosting":"自托管",
    "terminal":"终端","shell":"Shell","raspberry":"树莓派","pi":"Pi","desktop":"桌面",
    "environment":"环境","window":"窗口","themes":"主题","theme":"主题","unix":"Unix","like":"类",
    "git":"Git","service":"服务","hosts":"托管","stuff":"东西","assistance":"援助","charity":"慈善",
    "food":"美食","recipes":"食谱","drinks":"饮品","fashion":"时尚","clothing":"服装",
    "household":"家居","gardening":"园艺","agriculture":"农业","vehicle":"车辆","travel":"旅行",
    "flights":"航班","navigation":"导航","transport":"交通","railway":"铁路","climate":"气候",
    "geology":"地质","historical":"历史","infrastructure":"基础设施","satellite":"卫星","earth":"地球",
    "hacker":"黑客","mental":"心理","workout":"健身","exercise":"锻炼","nutritional":"营养",
    "sexual":"性","hrt":"HRT","trans":"跨性别","detoxing":"戒断","sobriety":"戒瘾","porn":"成人",
    "quitting":"戒烟","career":"职业","application":"申请","resume":"简历","portfolio":"作品集",
    "startup":"创业","collaboration":"协作","platforms":"平台","platform":"平台","personal":"个人",
    "finance":"财务","budgeting":"预算","investing":"投资","market":"市场","crypto":"加密货币",
    "shopping":"购物","electronics":"电子","mobile":"移动","phones":"手机","phone":"手机","pc":"PC",
    "hardware":"硬件","building":"装机","monitors":"显示器","keyboards":"键盘","keyboard":"键盘",
    "mice":"鼠标","toys":"玩具","collectibles":"收藏品","price":"价格","useful":"实用","events":"活动",
    "fun":"趣味","chat":"聊天","forums":"论坛","interactive":"互动","interesting":"有趣","lore":"传说",
    "mysteries":"谜团","paranormal":"灵异","modded":"魔改","untouched":"原版","launchers":"启动器",
    "launcher":"启动器","patchers":"补丁","modifiers":"修改器","device":"设备","optimization":"优化",
    "battery":"电池","screen":"屏幕","number":"号码","flash":"刷机","operating":"操作","systems":"系统",
    "operating-systems":"操作系统","camera":"相机","utilities":"工具","browsers":"浏览器",
    "rss":"RSS","do":"待办","notifications":"通知","widgets":"小组件","date":"日期","blockers":"拦截",
    "location":"定位","windows":"Windows","jailbreaking":"越狱","sideloading":"侧载","ipas":"IPA",
    "concerts":"演唱会","performances":"演出","dj":"DJ","mixes":"混音","livesets":"Live Set",
    "ambient":"环境音","lofi":"LoFi","spotify":"Spotify","playlist":"歌单","playlists":"歌单",
    "bots":"机器人","bot":"机器人","royalty":"版权","metadata":"元数据","album":"专辑",
    "album-art":"专辑封面","artwork":"封面","song":"歌曲","identification":"识别","lyric":"歌词",
    "karaoke":"卡拉OK","synced":"同步","lyrics":"歌词","notation":"记谱","spectrum":"频谱",
    "analyzers":"分析器","daws":"DAW","synths":"合成器","plugins":"插件","sfx":"音效","samples":"采样",
    "arabic":"阿拉伯语","bangla":"孟加拉语","bulgarian":"保加利亚语","great":"大","firewall":"防火墙",
    "czech":"捷克语","filipino":"菲律宾语","pinoy":"菲律宾","finnish":"芬兰语","french":"法语",
    "greek":"希腊语","hebrew":"希伯来语","hungarian":"匈牙利语","indian":"印度","indonesian":"印尼语",
    "italian":"意大利语","persian":"波斯语","polish":"波兰语","portuguese":"葡萄牙语",
    "romanian":"罗马尼亚语","slovak":"斯洛伐克语","spanish":"西班牙语","serbian":"塞尔维亚语",
    "swedish":"瑞典语","thai":"泰语","turkish":"土耳其语","ukrainian":"乌克兰语","uzbek":"乌兹别克语",
    "vietnamese":"越南语","other":"其他","pdf":"PDF","calibre":"Calibre","libraries":"图书馆",
    "library":"图书馆","e":"电子","kindle":"Kindle","fanfiction":"同人","stories":"故事","story":"故事",
    "newspapers":"报纸","newspaper":"报纸","visual":"视觉","magazines":"杂志","magazine":"杂志",
    "textbooks":"教科书","textbook":"教科书","stem":"STEM","quotes":"语录","poetry":"诗歌",
    "academic":"学术","papers":"论文","paper":"论文","manuals":"手册","manual":"手册","articles":"文章",
    "declassified":"解密","leaked":"泄露","esoteric":"秘传","cultural":"文化","abrahamic":"亚伯拉罕",
    "dharmic":"达摩","mockups":"样机","visualization":"可视化","design":"设计","digital":"数字",
    "brushes":"笔刷","configs":"配置","geometry":"几何","archive":"档案","mechanics":"力学",
    "database":"数据库","images":"图片","clipart":"剪贴画","poll":"投票","presentation":"演示",
    "hosted":"托管","wiki":"维基","alts":"备用","instances":"实例","verification":"验证","svg":"SVG",
    "icons":"图标","typescript":"TypeScript","udemy":"Udemy","coupons":"优惠券","forks":"分支",
    "fork":"分支","lounges":"聊天室","cartoon":"卡通","drama":"剧集","classics":"经典","film":"电影",
    "archives":"档案馆","replays":"回放","stremio":"Stremio","smart":"智能","firestick":"电视棒",
    "upcoming":"即将上映","subtitle":"字幕","subtitles":"字幕","sync":"同步","subtitles-sync":"字幕同步",
    "automation":"自动化","private":"私有","trackers":"追踪站","tracker":"追踪站","p2p":"P2P",
    "anime":"动画","anime-streaming":"动画流媒体","tv":"电视","channels":"频道","vpn":"VPN",
    # 规格词条（条目说明里的短标签）
    "4k":"4K","1080p":"1080P","dual audio":"双语音轨","dual-audio":"双语音轨","external subs":"外挂字幕",
    "external-subs":"外挂字幕","ad-toggle":"可关广告","ads":"广告","no ads":"无广告","open source":"开源",
    "open-source":"开源","cross-platform":"跨平台","multi-platform":"多平台","browser extension":"浏览器扩展",
    "requires account":"需注册","registration required":"需注册","no registration":"免注册",
    "usenet":"Usenet","torrent":"种子","magnet":"磁力","direct download":"直链","drm-free":"无 DRM",
    "windows":"Windows","macos":"macOS","linux":"Linux","android":"安卓","ios":"iOS",
    "self-hosted":"自托管","cli":"命令行","web app":"网页版","desktop app":"桌面端","free":"免费",
    "freemium":"部分免费","paid":"付费","open-source":"开源",
}

def _is_cjk(s):
    return any('\u4e00' <= c <= '\u9fff' for c in s)

def tr_heading(text):
    """把英文标题按词映射成中文；遇到未收录的专有名词则保留原文。"""
    text = text.strip()
    if not text:
        return text
    if text.lower() in TERMS:
        return TERMS[text.lower()]
    # 保留 "A / B" 结构
    parts = re.split(r'\s*/\s*', text)
    out = []
    for part in parts:
        words = [w for w in part.split() if w]
        res = []
        for w in words:
            key = w.lower().strip(',.')
            if key in TERMS:
                res.append(TERMS[key])
            elif len(w) >= 2 and any(c.isalpha() for c in w):
                return text  # 有生词就整体保留原文，避免中英混杂
            else:
                res.append(w)
        out.append(_join(res))
    return ' / '.join(out)

def _join(tokens):
    buf = ''
    for t in tokens:
        if not buf:
            buf = t
            continue
        if _is_cjk(t) and _is_cjk(buf[-1]):
            buf += t
        elif _is_cjk(t) or _is_cjk(buf[-1]):
            buf += ' ' + t if t[0].isascii() else t
        else:
            buf += ' ' + t
    return buf

# 少量人工修正（自动拼接后仍不顺的）
FIX = {
    "Stream Aggregators":"流媒体聚合站","Streaming Sites":"影视站","Streaming":"在线观看",
    "Download Sites":"下载站","Software Sites":"软件站","Download Directories":"下载目录",
    "Torrent Sites":"种子站","Torrent Clients":"种子客户端","Private Trackers":"私有追踪站",
    "Public Trackers":"公共追踪站","Anime Streaming":"动画在线看","Anime Downloading":"动画下载",
    "Music Streaming":"音乐在线听","Music Downloading":"音乐下载","Reading":"阅读",
    "Books":"图书","Educational":"教育","Educational Tools":"教育工具","Learning Sites":"学习站",
    "AI Chatbots":"AI 对话","AI Tools":"AI 工具","AI Indexes":"AI 索引","AI Agents":"AI 智能体",
    "Image Generation":"图像生成","Video Generation":"视频生成","Audio Generation":"音频生成",
    "Video Editing":"视频剪辑","Audio Editing":"音频剪辑","Photo Editing":"照片修图","3D Modeling":"3D 建模",
    "Design Resources":"设计资源","Fonts":"字体","Icons":"图标","Mockups":"样机",
    "Android Apps":"安卓应用","iOS Apps":"iOS 应用","Android Tools":"安卓工具","iOS Tools":"iOS 工具",
    "Linux Distros":"Linux 发行版","Linux Tools":"Linux 工具","Mac Tools":"Mac 工具",
    "Windows Tools":"Windows 工具","Windows Software":"Windows 软件",
    "Privacy Guides":"隐私指南","Privacy Tools":"隐私工具","VPN":"VPN","Proxy":"代理",
    "Password Managers":"密码管理器","Encrypted Email":"加密邮箱","Encrypted Messengers":"加密通讯",
    "Antivirus":"杀毒","Sandboxes / VMs":"沙盒 / 虚拟机","Online Scanners":"在线扫描",
    "File Scanners":"文件扫描","Network Security":"网络安全","Adblock Filters":"广告拦截规则",
    "DNS Adblocking":"DNS 广告拦截","DNS Providers":"DNS 服务商","Browser Extensions":"浏览器扩展",
    "Usenet Providers":"Usenet 服务商","Usenet Indexers":"Usenet 索引站","Debrid / Leeches":"网盘解析 / 离线下载",
    "Download Managers":"下载管理器","PDF Tools":"PDF 工具","OCR Tools":"OCR 识别",
    "Screen Recorders":"录屏","Video Players":"视频播放器","Music Players":"音乐播放器",
    "Subtitle Tools":"字幕工具","Translation Tools":"翻译工具","Text to Speech":"文字转语音",
    "Speech to Text":"语音转文字","Voice Cloning":"声音克隆","Background Removal":"抠图去背",
    "Image Upscaling":"图片放大","Image Editing":"图片编辑","Stock Images":"图库素材",
    "Screenshot Tools":"截图工具","Screen Mirroring":"投屏","Remote Desktop":"远程桌面",
    "Cloud Storage":"网盘","File Hosts":"文件托管","File Sharing":"文件分享","File Transfer":"文件传输",
    "Backup Tools":"备份工具","Data Recovery":"数据恢复","File Managers":"文件管理器",
    "Archive Tools":"压缩工具","Disk Tools":"磁盘工具","System Tools":"系统工具",
    "System Optimization":"系统优化","Driver Tools":"驱动工具","Bootable USBs":"启动盘",
    "Game Downloads":"游戏下载","Game Repacks":"游戏重打包","ROM Sites":"ROM 站","Emulators":"模拟器",
    "Emulation Tools":"模拟工具","Retro Games":"复古游戏","Browser Games":"浏览器游戏",
    "Puzzle Games":"益智游戏","Tabletop Games":"桌面游戏","Game Tools":"游戏工具",
    "Minecraft":"我的世界","Pokémon":"宝可梦","Gaming Tools":"游戏工具",
    "Audiobooks":"有声书","Audiobook Tools":"有声书工具","Ebooks":"电子书","Book Search":"图书搜索",
    "Comics / Manga":"漫画","Manga":"日漫","Comic Books":"美漫","Light Novels":"轻小说",
    "Fanfiction":"同人","Newspapers":"报纸","Magazines":"杂志","Academic Papers":"学术论文",
    "Textbooks":"教科书","Manuals":"手册","Cheat Sheets":"速查表","Quotes":"语录",
    "Courses":"课程","Documentaries":"纪录片","Science / Math":"科学 / 数学","Physics":"物理",
    "Chemistry":"化学","Biology":"生物","Space":"太空","History":"历史","Humanities":"人文",
    "Language Learning":"语言学习","Developer Learning":"开发者学习","Exam Prep":"备考",
    "Study Tools":"学习工具","Flashcards":"记忆卡","Dictionaries":"词典","Encyclopedias":"百科",
    "Maps":"地图","Weather":"天气","Travel":"旅行","Flights":"航班","Transport":"交通",
    "Food":"美食","Recipes":"食谱","Health":"健康","Mental Health":"心理健康","Workout":"健身",
    "Personal Finance":"个人财务","Career":"职业","Jobs":"工作","Shopping":"购物",
    "Price Tracking":"价格追踪","Electronics":"电子","Cameras":"相机","Keyboards":"键盘",
    "Monitors":"显示器","Toys":"玩具","Events":"活动","Forums":"论坛","Chat":"聊天",
    "Fun":"趣味","Random":"随机","Miscellaneous":"杂项","Backups":"备用站点",
    "Non-English":"非英语资源","Ash":"灰烬",
    "Score":"评分","Sections":"分区","Changelog":"更新日志","More Sections":"更多分区",
    "Beginners Guide":"入门指南","FAQs":"常见问题",
}


TERMS.update({
    "dedicated-server":"专用服务器","multi-server":"多服务器","p-stream forks":"P-Stream 分支",
    "external subtitles":"外挂字幕","external subs":"外挂字幕","subtitles":"字幕","subs":"字幕",
    "dub":"配音","dubs":"配音","dual audio":"双语音轨","audio":"音频","hd":"高清","full hd":"全高清",
    "no ads":"无广告","ad-free":"无广告","pop up":"弹窗","redirect":"跳转","redirects":"跳转",
    "registration":"需注册","login":"需登录","account":"账号","free":"免费","premium":"会员",
    "open source":"开源","open-source":"开源","self-hosted":"自托管","cross-platform":"跨平台",
    "browser":"浏览器","extension":"扩展","web":"网页","web app":"网页版","mobile":"手机",
    "desktop":"桌面","app":"应用","api":"API","cli":"命令行","docker":"Docker","portable":"便携版",
    "installer":"安装包","torrent":"种子","magnet":"磁力","watchlist":"追剧列表","auto-next":"自动下一集",
    "chromecast":"投屏","airplay":"AirPlay","dlna":"DLNA","hdr":"HDR","4k":"4K","1080p":"1080P",
    "720p":"720P","60fps":"60 帧","live":"直播","sports":"体育","anime":"动画","cartoon":"卡通",
    "movies":"电影","tv":"电视","music":"音乐","books":"书","audiobooks":"有声书","comics":"漫画",
    "manga":"漫画","light novels":"轻小说","subtitles sync":"字幕同步","trailer":"预告片",
    "requests":"求片区","comments":"评论","download":"下载","stream":"在线播放","streaming":"在线播放",
    "index":"索引","aggregator":"聚合站","aggregators":"聚合站","official":"官方","mirror":"镜像",
    "mirrors":"镜像","status":"状态","backup":"备用","beta":"测试版","alternative":"替代",
    "requires vpn":"需梯子","vpn required":"需梯子","no vpn":"免梯子","fast":"速度快","slow":"速度慢",
})

TERMS.update({
    "indexes":"索引", "helpful":"实用", "search":"搜索", "specialized":"专业", "self-hosting":"自托管",
    "multi-game sites":"多游戏站", "rubiks cube":"魔方", "multi-language":"多语言", "multi-lang":"多语言", "status":"状态", "tracking":"追踪",
    "linux apps":"Linux 应用", "mac apps":"Mac 应用", "android apps":"安卓应用",
    "linux video":"Linux 视频", "mac video":"Mac 视频", "linux audio":"Linux 音频",
})

for k, v in FIX.items():
    TERMS[k.lower()] = v

def zh(text):
    t = text.strip()
    if t in FIX:
        return FIX[t]
    return tr_heading(t)
