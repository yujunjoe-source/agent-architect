<div align="center">

# ✦ Agent Architect (`/architect` v2)

### 把你手里的所有 AI 工具编成一支梦之队 — 你只跟「首席架构师」说话，其余全自动派工、并行开发、异构盲审

[![Playbook](https://img.shields.io/badge/Skill-v2%20Resource%20Pool-60A5FA?style=for-the-badge)](https://yujunjoe-source.github.io/agent-architect/)
[![Modalities](https://img.shields.io/badge/CLI%20%7C%20MCP%20%7C%20Direct%20API-34D399?style=for-the-badge)](./presets.json)
[![Zero Dependencies](https://img.shields.io/badge/Python%203%20stdlib-3776AB?style=for-the-badge&logo=python&logoColor=white)](./scripts/call-api.py)
[![License: MIT](https://img.shields.io/badge/License-MIT-FBBF24?style=for-the-badge)](./LICENSE)

**动态资源池路由 · 不重叠并行写锁 · 异构交叉 QA · 多账号 429 自动容灾 · 零密钥落盘**

[🌐 官网介绍与可视化配置页](https://yujunjoe-source.github.io/agent-architect/) · [🚀 10 秒快速上手](#-三10-秒快速上手) · [🌉 搭配 Gemini Desktop Bridge](#-二黄金搭档搭配-gemini-desktop-bridge) · [💬 怎么用最爽](#-四怎么用最爽直接对你的-ai-说) · [❓ 小白 FAQ](#-六小白常见问题-faq)

</div>

---

> **🧠 说人话：这个仓库到底是干嘛用的？**
> 很多开发者手里同时有好几个 AI：比如 **Antigravity / Claude Code / Codex / OpenCode**，还有 **DeepSeek / GLM / 通义千问 / OpenRouter API**，甚至本地的 **Ollama** 和 **Gemini Desktop**。
> 平时你得自己切窗口、自己粘贴上下文、自己盯额度，而且同一个模型写完代码再让它自己检查，往往查不出自己的盲区。
>
> **装上 `Agent Architect` 后，玩法彻底变了：**
> 1. **你只需要登记“我手里有哪些 AI 工具”（`pool.json`）**，不用手动分配“谁当主程、谁当 QA”。
> 2. **你只管跟一个「首席架构师」提需求**（比如在 Antigravity 或 Claude Code 里输入 `/architect`）。
> 3. **架构师会自动动态派工**：根据任务要不要改文件、需要什么能力、哪家包月额度优先、谁还没被 429 限流，自动同时派出多个 Worker 并行干活，**强制让“不同厂商的模型”互相盲审代码**，最后只给你一份干净的验收结果。
>
> **English TL;DR**: Declare what AI tools you own (`pool.json` — CLI coding harnesses, MCP servers, and read-only Direct APIs). Talk only to one **Chief Architect** (`/architect`), and it dynamically splits tasks in parallel with disjoint write-locks, enforces cross-vendor QA (*"whoever writes, another model family reviews"*), prioritizes subscriptions before PAYG APIs, and fails over cleanly on rate limits.

---

## ✦ 一、核心能力一览（v2 动态资源池架构）

| 传统多 Agent 痛点 | Agent Architect v2 的解法 |
| :--- | :--- |
| **写死角色槽位**，换工具或加新模型就要改一大堆配置 | **可扩展 AI 资源池（`pool.json`）**：想加几个工具就加几个，支持同一 CLI 配多个账号池（`account`），架构师按任务动态选最合适的 Worker |
| **只支持本地 CLI**，没买多套高价订阅的小白用不起来 | **三大形态原生打通**：**CLI 编程工具**（写代码+跑测试）+ **MCP 特种工具**（深度调研/PDF/生图/浏览器）+ **Direct API**（几分钱调 DeepSeek/GLM/Qwen/OpenRouter/本地 Ollama 做只读盲审和辩论） |
| **并行改代码互相覆盖**、改坏仓库难收拾 | **不重叠写锁 + 结果契约**：每个 Worker 明确允许/禁止修改的路径，验收时强制核对 `git diff --name-only`；有路径重叠时自动串行或开 `git worktree` |
| **撞 429 限流或对话压缩后健忘** | **跨压缩状态持久化**：429 冷却状态与 PAYG 调用计次写入 `.agent-architect/state.json`，哪怕对话做了 `/compact` 压缩，架构师依然记得绕开冷却中的账号 |
| **调外部 API 担心泄露 `.env` 或密钥** | **硬性安全边界**：配置里绝不存明文 Key；内置 `scripts/call-api.py` 强制校验可信域名白名单、跳过 `.env*`/`.gitignore` 文件、正则扫描拦截 `sk-`/`AKIA`/`PRIVATE KEY` |

---

## ✦ 二、黄金搭档：搭配 [Gemini Desktop Bridge](https://github.com/yujunjoe-source/gemini-desktop-bridge)

如果你同时订阅了 **Google AI Pro / Ultra**，强烈推荐把本仓库与同系列开源项目 **[Gemini Desktop Bridge](https://github.com/yujunjoe-source/gemini-desktop-bridge)** 一起使用：

- **`Agent Architect` = 首席架构师（总指挥）**：负责拆解需求、协调多个写代码 Worker 并行开发、组织异构 QA 与最终验收。
- **`Gemini Desktop Bridge` = 接入指挥部的重型 MCP 特种兵**：把你官方 **Gemini Desktop** 桌面端变成标准 MCP Worker，**让你在编程 Agent 之外的 Gemini Desktop 权益也不再闲置**。

两者合体后，`setup.sh --auto` 会自动探测到本机的 `gemini-desktop-bridge` 并加入资源池。当你用 `/architect` 下达复杂项目需求时，架构师会自动把：
- 🔬 **万字级 Deep Research 深度调研**
- 📑 **批量多份 PDF 合同/论文交叉核对**
- 🔍 **大仓库只读代码盲审（绝不改仓库一个字节）**
- 🎨 **2048×2048 高清项目配图生成与自动落盘**

全部在后台静默派给 **Gemini Desktop** 异步执行，同时并行派 **Codex / Claude Code / OpenCode** 写业务代码——真正做到 **Agent-to-Agent 全自动协作，两套产品能力一起满血发挥**！

> 👉 前往安装配套桥梁：[github.com/yujunjoe-source/gemini-desktop-bridge](https://github.com/yujunjoe-source/gemini-desktop-bridge)（[官网介绍页](https://yujunjoe-source.github.io/gemini-desktop-bridge/)）

---

## ✦ 三、10 秒快速上手

### 方式 A：一行命令自动探测（最推荐，10 秒搞定）

自动扫描你电脑上已经装好的 CLI（`claude`、`codex`、`opencode`、`aider`、`gemini`、`cursor-agent`、`ollama`）、自动探测 `gemini-desktop-bridge`、并检查哪些 `*_API_KEY` 环境变量已设置（**只检测是否存在，绝不读取或上传任何密钥值**）：

```bash
curl -fsSL https://raw.githubusercontent.com/yujunjoe-source/agent-architect/main/setup.sh | bash -s -- --auto --host antigravity
```

### 方式 B：Clone 到本地再安装

```bash
git clone https://github.com/yujunjoe-source/agent-architect.git
cd agent-architect
./setup.sh --auto --host antigravity
```

> 支持的 `--host` 目标：`antigravity`、`claude-code`、`codex`、`opencode`、`cursor`、`generic`（项目内安装）。

### 方式 C：小白可视化网页配置器（勾选工具 + 多账号 + 一键复制）

打开 **[Agent Architect 官网配置页](https://yujunjoe-source.github.io/agent-architect/)**，像逛超市一样勾选你拥有的工具，自动生成极简 `pool.json` 和专属安装命令。

### 如需启用 Direct API（DeepSeek / GLM / Qwen / OpenRouter）

只需把 API Key 放进你的 Shell 环境变量（`~/.zshrc` 或 `~/.bashrc`），**永远不要写进 `pool.json`**：

```bash
export DEEPSEEK_API_KEY="your-key-here"
```

---

## ✦ 四、怎么用最爽？（直接对你的 AI 说）

装好后，打开你的宿主（Antigravity / Claude Code / Codex / OpenCode / Cursor），直接用 `/architect` 开头下指令即可：

- **并行开发 + 异构盲审**：
  > `/architect 帮我重构支付模块并补齐前端订单页：前后端并行写，写完自动换另一家模型做只读盲审，所有测试跑通后再给我汇报。`
- **重大架构先博弈再动手**：
  > `/architect 我在纠结这套数据同步该用 WebSocket 还是 SSE，先让红队和第三裁判博弈一轮，给我一张收敛表拍板后再写代码。`
- **联动 Gemini Desktop Bridge 做调研 + 落地**：
  > `/architect 先派 gemini-desktop 做一份 2026 竞品 Deep Research 报告并生成一张架构封面图，同时让编码 Worker 把脚手架搭好。`

---

## ✦ 五、配置长什么样？（极简 `pool.json`）

对绝大多数人来说，配置文件只需要不到 10 行（所有工具的默认能力、厂商族和可信端点都内置在 [`presets.json`](./presets.json) 里）：

```json
{
  "schema_version": 2,
  "host": "antigravity",
  "preference": "balanced",
  "workers": [
    "claude-code",
    "codex-cli",
    "deepseek-api",
    "gemini-desktop"
  ]
}
```

进阶用户还可以添加 `overrides` 和 `custom_workers`（例如为同一个 CLI 配置多个订阅账号做 429 自动容灾），详见 [`pool.example.json`](./pool.example.json)。

---

## ✦ 六、小白常见问题 FAQ

<details>
<summary><b>Q1：我手里只有 1 个 AI 订阅（比如只有 Antigravity 或只有 Claude Code），能用吗？</b></summary>

可以！即使你暂时没有任何外部 CLI，`/architect` 的任务拆解、写锁纪律、上下文瘦身和客观验收规则依然生效；如果你顺手配一个几块钱的 DeepSeek / GLM API（或本地免费 Ollama），立刻就能解锁**真正的跨厂商异构代码盲审**。
</details>

<details>
<summary><b>Q2：为什么 Direct API（DeepSeek / GLM 等）默认只用来做“只读审阅/辩论”，不让它直接写代码？</b></summary>

因为纯模型 API 没有本地终端和文件编辑工具链（Harness），硬用脚本拼多文件修改非常脆弱。让有完整工具链的 CLI 写代码+跑测试，让便宜高速的 Direct API 专门做**只读盲审、挑刺、辩论、总结**，是最稳、最省钱的组合。
</details>

<details>
<summary><b>Q3：把代码片段发给 Direct API 会不会把我的 `.env` 或私钥泄出去？</b></summary>

不会。`SKILL.md` 规定所有 Direct API 调用必须走内置的 [`scripts/call-api.py`](./scripts/call-api.py)：
1. 自动拦截 `.env*`、`.pem`、`.key`、SSH 私钥以及 `.gitignore` 里的文件；
2. 发送前自动正则扫描 `sk-`、`AKIA`、`ghp_`、`PRIVATE KEY` 等密钥特征，命中立刻中止；
3. 强制校验目标域名在 `presets.json` 的可信白名单内，防止恶意配置偷走你的 API Key；
4. 首次外发前会先向你确认，并限制单次会话最大调用次数。
</details>

<details>
<summary><b>Q4：我怎么知道架构师每次到底派了谁干活？</b></summary>

每次派工前，架构师都会输出一行透明路由回执（例如：`支付重构 → codex-cli (订阅, 写代码) | 盲审 QA → deepseek-api (异构厂商, 只读)`），既不用你操心分配，又让你随时一目了然。
</details>

---

## License

MIT — 详见 [LICENSE](./LICENSE)。
