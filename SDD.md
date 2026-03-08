# Software Design Document (SDD) / 软件设计文档

> 🌐 [English](#english) | [中文](#chinese)

---

<a name="english"></a>
## Software Design Document (English)

### 1. Project Summary

| Field | Value |
|-------|-------|
| **Application Name** | Ollama Model Manager |
| **Type** | Single-page Application (SPA) |
| **Technology** | Vanilla HTML5 / CSS3 / ES2022 JavaScript |
| **Dependencies** | None (Google Fonts loaded from CDN — optional) |
| **Target Environment** | Any modern browser opened as `file://` or `http://` |
| **Backend** | Ollama REST API (external, user-provided) |

---

### 2. Architecture

```
┌─────────────────────────────────────────────────┐
│                   index.html                    │
│                                                 │
│  ┌──────────┐  ┌─────────────┐  ┌───────────┐  │
│  │  Models  │  │ Pull Model  │  │  Config   │  │
│  │   Tab    │  │    Tab      │  │   Tab     │  │
│  └────┬─────┘  └──────┬──────┘  └─────┬─────┘  │
│       │               │               │         │
│  ┌────▼───────────────▼───────────────▼──────┐  │
│  │              STATE object                  │  │
│  │  { servers[], activeServer, pullJobs{} }  │  │
│  └────────────────────┬───────────────────────┘  │
│                       │                         │
│  ┌────────────────────▼───────────────────────┐  │
│  │           Persistence Layer                │  │
│  │   localStorage  +  File System Access API  │  │
│  └────────────────────────────────────────────┘  │
└─────────────────────┬───────────────────────────┘
                      │ fetch() / ReadableStream
              ┌───────▼────────┐
              │  Ollama REST   │
              │  API Server    │
              │  :11434        │
              └────────────────┘
```

---

### 3. Module Breakdown

#### 3.1 State Management

```javascript
const STATE = {
  servers: [],        // Array of { id, name, host, port }
  activeServer: null, // Currently selected server object
  pullJobs: {},       // Map of jobId → { id, name, pct, status, done, error }
};
```

State is the single source of truth. All UI renders from it.

#### 3.2 Persistence Layer

Two-tier persistence:

| Tier | Mechanism | Scope | Always Active |
|------|-----------|-------|---------------|
| Primary | `localStorage` | Browser profile | ✅ Yes |
| Secondary | File System Access API (`showSaveFilePicker`) | Local `.json` file | ❌ Optional |

On every `save()` call, both tiers are written (if file is linked).  
On load, `localStorage` is read first; `File System Access` is only used if the user explicitly links a file.

#### 3.3 Tab System

Pure CSS + JS tab switcher:
- Each tab panel: `<div class="tab-panel">` — hidden by default, shown when `.active`
- `switchTab(name)` toggles `.active` class on both buttons and panels
- Tab `models` triggers `loadModels()` on every switch to keep data fresh

#### 3.4 Server Management

CRUD operations on `STATE.servers`:

| Function | Action |
|----------|--------|
| `showAddServer()` | Opens form in "Add" mode |
| `editServer(id)` | Opens form pre-filled in "Edit" mode |
| `saveServer()` | Adds new or updates existing (determined by `_editId`) |
| `selectServer(id)` | Sets `STATE.activeServer` |
| `deleteServer(id)` | Removes from array after confirmation |
| `pingServer(srv)` | `fetch /api/tags` with 3s timeout → returns `true/false` |

#### 3.5 Model Management

| Function | API Call | Notes |
|----------|----------|-------|
| `loadModels()` | `GET /api/tags` | Renders card grid |
| `deleteModel(name)` | `DELETE /api/delete` | Requires confirmation dialog |

#### 3.6 Pull / Download System

Two-phase streaming:

**Phase 1:** `POST /api/pull` with `{ name, stream: true }`  
**Phase 2:** Read `ReadableStream` line-by-line using `getReader()`:

```
while (reader.read()) {
  JSON.parse each newline-delimited chunk
  → update job.pct = completed/total * 100
  → update job.status with human-readable text
}
```

Auto-hide logic:
- Queue shown when any job exists
- 10-minute `setTimeout` started when **all** jobs settle (`done || error`)
- Timer cancelled whenever a new pull starts (`cancelQueueHide()`)

#### 3.7 CORS Handling

The app sends no credentials (`mode: 'cors'` default). Ollama must return:

```
Access-Control-Allow-Origin: *
```

When opened via `file://`, browsers send `Origin: null`.  
Ollama's `OLLAMA_ORIGINS=*` makes it echo `*` back for all origins including `null`.

---

### 4. API Reference

| Endpoint | Method | Used For |
|----------|--------|----------|
| `/api/tags` | GET | List installed models, ping check |
| `/api/delete` | DELETE | Remove a model by name |
| `/api/pull` | POST | Stream-download a new model |

All requests use `AbortSignal.timeout()` for network resilience.

---

### 5. UI Component Map

```
header
  └─ .logo  .server-badge (click → Config tab)

nav
  └─ .tab-btn × 3

main
  ├─ #tab-models
  │   └─ .model-grid → .model-card × N
  │       └─ [Delete btn → confirmDialog → deleteModel()]
  │
  ├─ #tab-pull
  │   ├─ #pull-jobs-section (Download Queue)
  │   ├─ .card (Pull a Model input)
  │   └─ .card (Popular Models → .lib-item × 10)
  │
  └─ #tab-config
      ├─ .server-list → .server-item × N
      ├─ #add-server-card (Add/Edit form)
      ├─ Active Server display
      └─ Config File (Local Disk) section

#confirm-overlay (modal dialog)
#toast-container (notification stack)
```

---

### 6. Security Notes

- No data is sent to any third-party server
- Ollama API is accessed directly by the browser — no proxy
- The File System Access API requires explicit user permission (browser file picker)
- No authentication is implemented — assumes Ollama runs on a trusted LAN

---

<a name="chinese"></a>
## 软件设计文档（中文）

### 1. 项目概况

| 字段 | 内容 |
|------|------|
| **应用名称** | Ollama 模型管理器 |
| **类型** | 单页应用（SPA） |
| **技术栈** | 原生 HTML5 / CSS3 / ES2022 JavaScript |
| **外部依赖** | 无（Google Fonts 通过 CDN 加载，可选） |
| **运行环境** | 任何现代浏览器（`file://` 或 `http://` 均可） |
| **后端** | Ollama REST API（用户自行部署） |

---

### 2. 架构概览

```
┌─────────────────────────────────────────────────┐
│                   index.html                    │
│                                                 │
│  ┌──────────┐  ┌─────────────┐  ┌───────────┐  │
│  │  模型列表 │  │  拉取模型   │  │   配置    │  │
│  │  标签页  │  │   标签页    │  │  标签页   │  │
│  └────┬─────┘  └──────┬──────┘  └─────┬─────┘  │
│       │               │               │         │
│  ┌────▼───────────────▼───────────────▼──────┐  │
│  │              STATE 状态对象                │  │
│  │  { servers[], activeServer, pullJobs{} }  │  │
│  └────────────────────┬───────────────────────┘  │
│                       │                         │
│  ┌────────────────────▼───────────────────────┐  │
│  │               持久化层                     │  │
│  │   localStorage  +  File System Access API  │  │
│  └────────────────────────────────────────────┘  │
└─────────────────────┬───────────────────────────┘
                      │ fetch() / ReadableStream
              ┌───────▼────────┐
              │  Ollama REST   │
              │  API 服务器     │
              │  :11434        │
              └────────────────┘
```

---

### 3. 模块说明

#### 3.1 状态管理

```javascript
const STATE = {
  servers: [],        // 服务器列表 { id, name, host, port }
  activeServer: null, // 当前选中的服务器对象
  pullJobs: {},       // 下载任务 jobId → { id, name, pct, status, done, error }
};
```

STATE 是唯一的真实数据源，所有 UI 渲染均基于它。

#### 3.2 持久化层

双层持久化机制：

| 层级 | 机制 | 范围 | 是否始终启用 |
|------|------|------|------------|
| 主层 | `localStorage` | 浏览器配置文件 | ✅ 是 |
| 副层 | File System Access API (`showSaveFilePicker`) | 本地 `.json` 文件 | ❌ 可选 |

每次 `save()` 调用时，两层均写入（如果已链接文件）。  
加载时优先读 `localStorage`；File System Access 仅在用户明确链接文件后使用。

#### 3.3 标签页系统

纯 CSS + JS 标签切换器：
- 每个标签面板：`<div class="tab-panel">` — 默认隐藏，激活时显示
- `switchTab(name)` 在按钮和面板上切换 `.active` 类
- 切换到 `models` 标签时触发 `loadModels()`，保持数据最新

#### 3.4 服务器管理

STATE.servers 的 CRUD 操作：

| 函数 | 操作 |
|------|------|
| `showAddServer()` | 以「添加」模式打开表单 |
| `editServer(id)` | 以「编辑」模式打开预填表单 |
| `saveServer()` | 新增或更新（由 `_editId` 决定） |
| `selectServer(id)` | 设置 `STATE.activeServer` |
| `deleteServer(id)` | 确认后从数组中删除 |
| `pingServer(srv)` | `fetch /api/tags`（3 秒超时）→ 返回 `true/false` |

#### 3.5 模型管理

| 函数 | API 调用 | 说明 |
|------|----------|------|
| `loadModels()` | `GET /api/tags` | 渲染模型卡片网格 |
| `deleteModel(name)` | `DELETE /api/delete` | 需要确认对话框 |

#### 3.6 拉取 / 下载系统

两阶段流式传输：

**阶段一：** `POST /api/pull`（`{ name, stream: true }`）  
**阶段二：** 使用 `getReader()` 逐行读取 `ReadableStream`：

```
while (reader.read()) {
  JSON.parse 每一行
  → 更新 job.pct = completed/total * 100
  → 更新 job.status（人类可读文本）
}
```

自动隐藏逻辑：
- 只要有任务就显示队列
- 所有任务完成（`done || error`）后，启动 10 分钟 `setTimeout`
- 每当新拉取开始时，取消定时器（`cancelQueueHide()`）

#### 3.7 CORS 处理

应用不发送凭证（默认 `mode: 'cors'`）。Ollama 需返回：

```
Access-Control-Allow-Origin: *
```

通过 `file://` 打开时，浏览器发送 `Origin: null`。  
设置 `OLLAMA_ORIGINS=*` 后，Ollama 对所有来源（包括 `null`）响应 `*`。

---

### 4. API 参考

| 端点 | 方法 | 用途 |
|------|------|------|
| `/api/tags` | GET | 列出已安装模型 / ping 检测 |
| `/api/delete` | DELETE | 按名称删除模型 |
| `/api/pull` | POST | 流式下载新模型 |

所有请求均使用 `AbortSignal.timeout()` 提高网络可靠性。

---

### 5. UI 组件结构

```
header
  └─ .logo  .server-badge（点击 → 配置标签页）

nav
  └─ .tab-btn × 3

main
  ├─ #tab-models（模型列表）
  │   └─ .model-grid → .model-card × N
  │       └─ [删除按钮 → confirmDialog → deleteModel()]
  │
  ├─ #tab-pull（拉取模型）
  │   ├─ #pull-jobs-section（下载队列）
  │   ├─ .card（拉取模型输入框）
  │   └─ .card（热门模型 → .lib-item × 10）
  │
  └─ #tab-config（配置）
      ├─ .server-list → .server-item × N
      ├─ #add-server-card（添加/编辑表单）
      ├─ 活跃服务器显示
      └─ Config File（本地磁盘）区域

#confirm-overlay（模态确认对话框）
#toast-container（通知消息堆栈）
```

---

### 6. 安全说明

- 不向任何第三方服务器发送数据
- Ollama API 由浏览器直接访问，无代理
- File System Access API 需要用户明确授权（浏览器文件选择器）
- 未实现身份验证——假设 Ollama 运行在可信局域网中
