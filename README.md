# FMHY 中文版 iOS

把 [FMHY](https://github.com/fmhy/FMHY)（FreeMediaHeckYeah）官方 wiki 全量离线内置的 iOS 阅读器：分类与分区中文化，支持搜索、收藏、备用地址与一键跳转。

- 数据来源：`fmhy/FMHY.wiki`（社区维护的免费资源索引）
- 收录：15 个分类、约 1.1 万条资源
- 汉化范围：分类名、分区名、规格词条；条目名称与站点说明保留原文
- 纯本地运行，无账号、无统计、无网络请求（除打开链接）

## 目录

```
FMHYCN/            SwiftUI 源码 + fmhy.json（离线数据）
tools/             数据管线（wiki markdown → fmhy.json）与工程生成脚本
wiki/              上游 wiki 快照（构建数据用，可选）
```

## 重新生成数据

```bash
git clone --depth 1 https://github.com/fmhy/FMHY.wiki.git wiki
python3 tools/build_data.py      # 输出 FMHYCN/fmhy.json
python3 tools/gen_project.py     # 重新生成 project.pbxproj（改了文件列表才需要）
```

## 构建

GitHub Actions 手动触发 `Build unsigned IPA`，产物为未签名 ipa，可自签或侧载。

说明：本项目为个人学习用的非官方客户端，资源均为第三方站点，与作者无关。
