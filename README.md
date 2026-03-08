# Ollama Model Manager — README

Demo Video https://youtu.be/TIk203moFOo

> 🌐 [English](#english) | [中文](#chinese)

---

<a name="english"></a>
## 🦙 Ollama Model Manager (English)

A **zero-dependency, single HTML file** web app for managing your Ollama AI models.  
No installation required — just open `index.html` in any modern browser.

### Features

| Tab | Description |
|-----|-------------|
| 📦 **Models** | View all installed models with metadata (size, parameters, quantization). Delete with confirmation. |
| ⬇️ **Pull Model** | Download new models by name/tag. Live streaming progress bar (0–100%). |
| ⚙️ **Config** | Manage multiple Ollama servers (add / edit / delete / switch). Save config to local disk. |

### Quick Start

1. Make sure Ollama is running with `OLLAMA_ORIGINS=*`
2. Open `index.html` directly in Chrome/Firefox
3. Go to **Config** → **+ Add Server** → enter your Ollama host & port
4. Click **Use** to set it as active
5. Switch to **Models** to see your installed models

### File Structure

```
Ollama-Model-Manager/
├── index.html          # Main application (all-in-one)
├── serve.sh            # Optional: local HTTP server launcher
├── fix-ollama-cors.sh  # One-time CORS fix script for Docker-based Ollama
└── doc/
    ├── README.md       # This file
    ├── INSTALLATION.md # Setup & CORS configuration guide
    ├── WALKTHROUGH.md  # Feature walkthrough with screenshots
    └── SDD.md          # Software Design Document
```

---

<a name="chinese"></a>
## 🦙 Ollama 模型管理器（中文）

一个**零依赖、单 HTML 文件**的 Ollama AI 模型管理网页应用。  
无需安装任何软件，直接用浏览器打开 `index.html` 即可使用。

### 功能特性

| 标签页 | 说明 |
|--------|------|
| 📦 **模型列表** | 查看所有已安装模型（大小、参数量、量化级别等）。支持确认删除。 |
| ⬇️ **拉取模型** | 按名称/标签下载新模型。实时流式进度条（0–100%）。 |
| ⚙️ **配置** | 管理多个 Ollama 服务器（添加 / 编辑 / 删除 / 切换）。支持配置导出到本地磁盘。 |

### 快速开始

1. 确保 Ollama 以 `OLLAMA_ORIGINS=*` 启动
2. 用 Chrome / Firefox 直接打开 `index.html`
3. 进入 **配置** → **+ 添加服务器** → 填写 Ollama 的 IP 和端口
4. 点击 **使用** 设置为当前活跃服务器
5. 切换到 **模型列表** 即可看到已安装的模型

### 文件结构

```
Ollama-Model-Manager/
├── index.html          # 主应用（一体化文件）
├── serve.sh            # 可选：本地 HTTP 服务器启动脚本
├── fix-ollama-cors.sh  # 一次性 CORS 修复脚本（Docker 版 Ollama）
└── doc/
    ├── README.md       # 本文件
    ├── INSTALLATION.md # 安装与 CORS 配置指南
    ├── WALKTHROUGH.md  # 功能演示与截图
    └── SDD.md          # 软件设计文档
```
