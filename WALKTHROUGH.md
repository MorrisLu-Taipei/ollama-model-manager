# Walkthrough / 功能演示

> 🌐 [English](#english) | [中文](#chinese)

---

<a name="english"></a>
## Walkthrough (English)

### Overview

Ollama Model Manager is a self-contained HTML/JS application for managing AI models on any Ollama server. It works entirely in the browser — no backend, no build step, no dependencies.

---

### Tab 1 — ⚙️ Config

**Purpose:** Connect to one or more Ollama servers.

**How to use:**
1. Click **+ Add Server**
2. Fill in a nickname, host/IP, and port (default `11434`)
3. Click **Save Server**
4. The server appears in the list with a live ping indicator (🟢 online / 🔴 offline)
5. Click **Use** to make it active — the header badge updates instantly

**Edit a server:**
- Click ✏️ on any server row
- The form pre-fills with existing values and the title changes to "Edit Server"
- Make changes and click **Update Server**

**Save config to disk:**
- **🔗 Link File** (Chrome/Edge) — picks a `.json` file on disk; auto-saves every time you change a server
- **⬇ Export JSON** — downloads `ollama-config.json` (works in all browsers)
- **⬆ Import JSON** — restores a previously exported config

> Settings always persist in `localStorage` as a fallback.

---

### Tab 2 — 📦 Models

**Purpose:** View and delete installed models on the active server.

**What you see:**
- Model cards with name, tag, file size, parameter count, quantization level, family, and last modified date
- Each model has a unique emoji icon (🦙 Llama, 💎 Gemma, 🌬️ Mistral, etc.)

**Delete a model:**
1. Click **🗑 Delete** on the model card
2. Confirm in the dialog
3. The model is permanently removed from Ollama via `DELETE /api/delete`

**Refresh:** Click ↻ Refresh to re-fetch the model list manually.

---

### Tab 3 — ⬇️ Pull Model

**Layout (top to bottom):**
1. **Download Queue** — visible only when downloads are active or recently completed (auto-hides 10 min after all jobs finish)
2. **Pull a Model** — input field + Pull button
3. **Popular Models** — curated list of 10 popular models with version tag pills

**Pull by name:**
1. Type a model name in the input (e.g. `llama3:8b`, `gemma3:12b`)
2. Click **⬇️ Pull**
3. The Download Queue appears at the top with a live progress bar

**Pull from Popular Models:**
- Click a **tag pill** (e.g. `7b`, `13b`) to auto-fill the input field
- Click the **Pull** button on a model card to start immediately

**Progress tracking:**
- Real-time streaming via Ollama's `POST /api/pull` with `stream: true`
- Shows percentage (0–100%) and bytes downloaded / total
- Job cards turn green on success (✅), red on error (❌)
- Multiple concurrent downloads are supported

---

### Key Design Decisions

- **Single file** — entire app is `index.html`, no external JS/CSS files loaded from disk
- **localStorage backup** — config always saved locally, disk linking is optional
- **Streaming fetch** — uses `ReadableStream` for real-time download progress
- **CORS-aware** — requires Ollama's `OLLAMA_ORIGINS=*` when opened via `file://`

---

<a name="chinese"></a>
## 功能演示（中文）

### 概览

Ollama 模型管理器是一个自包含的 HTML/JS 应用，用于管理任意 Ollama 服务器上的 AI 模型。  
完全在浏览器中运行——无后端、无构建步骤、无依赖项。

---

### 标签一 — ⚙️ 配置

**用途：** 连接一个或多个 Ollama 服务器。

**使用方法：**
1. 点击 **+ 添加服务器**
2. 填写昵称、主机 IP 和端口（默认 `11434`）
3. 点击 **保存服务器**
4. 服务器会显示在列表中，带实时 ping 状态（🟢 在线 / 🔴 离线）
5. 点击 **使用** 将其设为活跃——标题栏状态标签即时更新

**编辑服务器：**
- 点击任意服务器行上的 ✏️ 按钮
- 表单会预填当前值，标题变为「编辑服务器」
- 修改后点击 **更新服务器**

**将配置保存到磁盘：**
- **🔗 链接文件**（Chrome/Edge）— 在磁盘上选择 `.json` 文件，每次修改自动保存
- **⬇ 导出 JSON** — 下载 `ollama-config.json`（所有浏览器均支持）
- **⬆ 导入 JSON** — 还原之前导出的配置

> 配置始终自动保存到浏览器 `localStorage` 作为备份。

---

### 标签二 — 📦 模型列表

**用途：** 查看并删除活跃服务器上已安装的模型。

**显示内容：**
- 模型卡片，包含名称、标签、文件大小、参数量、量化级别、系列及最后修改日期
- 每个模型有独特的 emoji 图标（🦙 Llama、💎 Gemma、🌬️ Mistral 等）

**删除模型：**
1. 点击模型卡片上的 **🗑 删除**
2. 在确认对话框中确认
3. 模型将通过 `DELETE /api/delete` 从 Ollama 永久删除

**刷新：** 点击 ↻ 刷新可手动重新获取模型列表。

---

### 标签三 — ⬇️ 拉取模型

**页面布局（从上到下）：**
1. **下载队列** — 仅在有下载任务或最近完成时显示（所有任务完成后 10 分钟自动隐藏）
2. **拉取模型** — 输入框 + 拉取按钮
3. **热门模型** — 10 个精选热门模型列表，带版本标签按钮

**按名称拉取：**
1. 在输入框中输入模型名（如 `llama3:8b`、`gemma3:12b`）
2. 点击 **⬇️ 拉取**
3. 下载队列显示在顶部，带实时进度条

**从热门模型拉取：**
- 点击**标签按钮**（如 `7b`、`13b`）自动填入输入框
- 点击模型卡片上的 **拉取** 按钮立即开始下载

**进度追踪：**
- 通过 Ollama 的 `POST /api/pull`（`stream: true`）实时流式传输
- 显示百分比（0–100%）和已下载 / 总大小
- 任务卡片成功后变为绿色（✅），失败后变为红色（❌）
- 支持多个同时下载任务

---

### 关键设计决策

- **单文件** — 整个应用就是一个 `index.html`，不从磁盘加载任何外部 JS/CSS
- **localStorage 备份** — 配置始终在本地保存，磁盘链接为可选功能
- **流式 fetch** — 使用 `ReadableStream` 实现实时下载进度
- **CORS 感知** — 通过 `file://` 打开时，需要 Ollama 设置 `OLLAMA_ORIGINS=*`
