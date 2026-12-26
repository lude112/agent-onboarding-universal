# 执行型 Agent 入职包 v1.2.1

一份执行规矩配置，哪都能装。入职维护 agent 只维护一份（主号云电脑或服务器），新号、新平台只拉取本包配置，不再各装一个 agent。

## 包里有什么

- `core/执行规矩核心.md` — 执行规矩规矩全文，写入目标的 AGENTS.md 永久生效
- `core/执行规矩核心-短版.txt` — 字数受限平台（自定义指令等）用的短版
- `install/bootstrap.sh` — 一键安装：标记块写入、自动备份、重复运行不重复写
- `install/check_consistency.py` — 一致性检查：规矩块被删或被改就自动恢复，挂 cron 每 10 分钟查一次
- `platforms/正式安装流程.md` — Muse 多账号：隔离测试、新开旁聊正式安装、不记记忆、验收与更新
- `platforms/主人旁聊指令.txt` — 主人在目标号新旁聊粘贴的一句话正式安装指令
- `platforms/各平台安装.md` — Muse 新号、服务器/DSH/Hermes、本地电脑、聊天平台、手机分别怎么装
- `验收探针.md` — 五道探针打分，80 分以上算达标
- `VERSION` — 版本号，各号回报版本对齐更新
- `LICENSE` — MIT 协议，署名 lude112
- `来源说明.md` — 原创声明与思路借鉴说明

## 快速开始

有终端的目标（Muse 云电脑、服务器、本地、agent 框架）：

```bash
bash install/bootstrap.sh --target <目标 agent 的 home 或工作目录>
bash install/bootstrap.sh --target <目录> --check   # 验证规矩块完整
python3 install/check_consistency.py --target <目录>            # 手动一致性检查检查一次
```

没终端的聊天平台：把 `core/执行规矩核心.md`（或短版）贴进自定义指令/项目指令。

## 设计原则

- 脑子一份，手是各号自己的 agent：中央维护仓库，各号拉取自更新。
- 一致性检查用纯脚本：不拒绝、不抽风、不烧额度；判断类工作才调模型。
- 脱敏：不含密钥、账号、私人记忆，可公开分发；私人层只走私有仓库。
- 可逆：写入前备份，卸载删标记块即可，不动标记块外内容。
