# Installation & Setup Guide / 安装与配置指南

> 🌐 [English](#english) | [中文](#chinese)

---

<a name="english"></a>
## Installation & Setup Guide (English)

### Prerequisites

| Requirement | Notes |
|-------------|-------|
| **Ollama** | Running locally or on a LAN machine |
| **Browser** | Chrome 90+, Firefox 88+, Edge 90+ |
| **Network** | Browser must be able to reach the Ollama host on port 11434 |

No Node.js, Python, or any other runtime is required for the app itself.

---

### Step 1 — Get the App

Download or clone the project:

```bash
git clone <repo-url> Ollama-Model-Manager
# or just copy index.html to any folder
```

---

### Step 2 — Fix CORS (Required for file:// usage)

When you open `index.html` directly from your filesystem, the browser sends  
`Origin: null` with every request. Ollama must be configured to allow this.

#### Option A — Docker (recommended)

Recreate your Ollama container with `-e OLLAMA_ORIGINS=*`:

```bash
docker stop ollama && docker rm ollama

docker run -d \
  --name ollama \
  --runtime=nvidia \          # remove if no GPU
  -p 11434:11434 \
  -v /your/ollama/data:/root/.ollama \
  -e OLLAMA_ORIGINS='*' \
  -e OLLAMA_HOST=0.0.0.0:11434 \
  --restart=always \
  ollama/ollama:latest
```

#### Option B — Systemd service

```bash
sudo systemctl edit ollama   # opens override editor
```
Add:
```ini
[Service]
Environment="OLLAMA_ORIGINS=*"
```
Then restart:
```bash
sudo systemctl restart ollama
```

#### Option C — Manual / Development

```bash
OLLAMA_ORIGINS='*' ollama serve
```

#### Verify CORS is working

```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "Origin: null" http://127.0.0.1:11434/api/tags
# Expected output: 200
```

---

### Step 3 — Open the App

Simply double-click `index.html` — no web server needed once CORS is fixed.

---

### Step 4 — Add Your Server

1. Click the **⚙️ Config** tab
2. Click **+ Add Server**
3. Fill in:
   - **Nickname**: e.g. `Home Server`
   - **Host / IP**: e.g. `192.168.1.69` or `127.0.0.1`
   - **Port**: `11434`
4. Click **Save Server**
5. Click **Use** to make it active
6. The green dot in the header confirms the connection

---

### Saving Config to Disk

In the **Config** tab → **Config File (Local Disk)** section:

| Button | Description |
|--------|-------------|
| 🔗 **Link File** | Chrome/Edge only — picks a `.json` file; auto-saves on every change |
| ⬇ **Export JSON** | Downloads `ollama-config.json` to your Downloads folder |
| ⬆ **Import JSON** | Loads a previously exported config file |

> Settings are always backed up in `localStorage` automatically.

---

### Troubleshooting

| Problem | Solution |
|---------|----------|
| "NetworkError" from `file://` | CORS not configured — follow Step 2 |
| Green dot missing | Ollama unreachable — check host/port in Config |
| Models tab empty | Server selected but no models pulled yet — go to Pull Model tab |
| Pull fails with 404 | Model name typo — check [ollama.com/library](https://ollama.com/library) |

---

<a name="chinese"></a>
## 安装与配置指南（中文）

### 前置条件

| 需求 | 说明 |
|------|------|
| **Ollama** | 在本机或局域网中运行 |
| **浏览器** | Chrome 90+、Firefox 88+、Edge 90+ |
| **网络** | 浏览器能访问 Ollama 所在主机的 11434 端口 |

本应用本身不需要 Node.js、Python 或任何其他运行环境。

---

### 第一步 — 获取应用

下载或克隆项目：

```bash
git clone <repo-url> Ollama-Model-Manager
# 或直接把 index.html 复制到任意文件夹
```

---

### 第二步 — 修复 CORS（直接用 file:// 必须）

从本地文件系统打开 `index.html` 时，浏览器会在每次请求中带上 `Origin: null`。  
Ollama 必须配置为允许此来源。

#### 方式 A — Docker（推荐）

重建 Ollama 容器，添加 `-e OLLAMA_ORIGINS=*`：

```bash
docker stop ollama && docker rm ollama

docker run -d \
  --name ollama \
  --runtime=nvidia \          # 无 GPU 可去掉此行
  -p 11434:11434 \
  -v /your/ollama/data:/root/.ollama \
  -e OLLAMA_ORIGINS='*' \
  -e OLLAMA_HOST=0.0.0.0:11434 \
  --restart=always \
  ollama/ollama:latest
```

#### 方式 B — Systemd 服务

```bash
sudo systemctl edit ollama   # 打开 override 编辑器
```
添加内容：
```ini
[Service]
Environment="OLLAMA_ORIGINS=*"
```
然后重启：
```bash
sudo systemctl restart ollama
```

#### 方式 C — 手动 / 开发环境

```bash
OLLAMA_ORIGINS='*' ollama serve
```

#### 验证 CORS 是否生效

```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "Origin: null" http://127.0.0.1:11434/api/tags
# 预期输出：200
```

---

### 第三步 — 打开应用

CORS 修复后，直接**双击 `index.html`** 即可使用，无需 Web 服务器。

---

### 第四步 — 添加服务器

1. 点击 **⚙️ 配置** 标签
2. 点击 **+ 添加服务器**
3. 填写：
   - **昵称**：如 `家庭服务器`
   - **主机 / IP**：如 `192.168.1.69` 或 `127.0.0.1`
   - **端口**：`11434`
4. 点击 **保存服务器**
5. 点击 **使用** 设置为活跃服务器
6. 顶部状态栏出现绿点即表示连接成功

---

### 将配置保存到磁盘

在 **配置** 标签 → **Config File (Local Disk)** 区域：

| 按钮 | 说明 |
|------|------|
| 🔗 **Link File（链接文件）** | 仅 Chrome/Edge — 选择一个 `.json` 文件，每次修改自动保存 |
| ⬇ **Export JSON（导出）** | 下载 `ollama-config.json` 到下载文件夹 |
| ⬆ **Import JSON（导入）** | 加载之前导出的配置文件 |

> 配置始终自动备份在浏览器 `localStorage` 中。

---

### 常见问题排查

| 问题 | 解决方法 |
|------|---------|
| `file://` 页面出现 "NetworkError" | CORS 未配置 — 按第二步操作 |
| 顶部状态点不变绿 | Ollama 不可达 — 检查配置中的主机/端口 |
| 模型列表为空 | 服务器已连接但尚未下载模型 — 进入拉取模型页面 |
| 拉取失败 404 | 模型名拼写错误 — 检查 [ollama.com/library](https://ollama.com/library) |
