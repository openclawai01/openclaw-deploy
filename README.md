# OpenClaw 一键部署工具

## 项目介绍

这是一个用于一键部署和配置 OpenClaw（小龙虾）AI 执行引擎的工具包。OpenClaw 是一款强大的 AI 执行引擎，支持本地运行、多渠道集成和智能任务执行。

## 功能特性

- 🚀 **一键安装** - 自动检测系统环境并安装所需依赖
- 🔧 **自动配置** - 智能配置 OpenClaw 环境和 API 连接
- 🌐 **多平台支持** - 支持 Windows、macOS、Linux
- 📦 **版本管理** - 自动安装最新稳定版本
- 🔌 **服务管理** - 便捷启动、停止和重启 OpenClaw 服务

## 系统要求

- **操作系统**：Windows 10+ / macOS 12+ / Linux
- **运行环境**：Node.js 22.0 或更高版本
- **网络连接**：需要访问互联网以下载依赖
- **硬件要求**：2GB+ 内存，20GB+ 磁盘空间

## 快速开始

### Windows 安装

```powershell
# 打开 PowerShell（以管理员身份运行）
iwr -useb https://raw.githubusercontent.com/yourusername/openclaw-deploy/main/scripts/install-windows.ps1 | iex
```

### macOS/Linux 安装

```bash
# 打开终端
curl -fsSL https://raw.githubusercontent.com/yourusername/openclaw-deploy/main/scripts/install-unix.sh | bash
```

## 安装步骤

1. **运行安装脚本** - 选择适合您系统的安装命令
2. **配置大模型 API** - 按照提示输入您的大模型 API 密钥
3. **启动服务** - 安装完成后自动启动 OpenClaw 服务
4. **访问控制台** - 打开浏览器访问 `http://localhost:18789`

## 服务管理

### 启动服务

```bash
# Windows
openclaw start

# macOS/Linux
openclaw start
```

### 停止服务

```bash
# Windows
openclaw stop

# macOS/Linux
openclaw stop
```

### 重启服务

```bash
# Windows
openclaw restart

# macOS/Linux
openclaw restart
```

### 查看服务状态

```bash
# Windows
openclaw status

# macOS/Linux
openclaw status
```

## 配置管理

### 配置文件位置

- **Windows**：`%USERPROFILE%\.openclaw\config.json`
- **macOS/Linux**：`~/.openclaw/config.json`

### 常用配置项

```json
{
  "gateway": {
    "port": 18789,
    "host": "localhost"
  },
  "llm": {
    "provider": "openai",
    "apiKey": "your-api-key",
    "model": "gpt-4"
  }
}
```

## 常见问题

### 端口被占用

如果 18789 端口被占用，可以修改配置文件中的端口号：

```json
{
  "gateway": {
    "port": 8080
  }
}
```

### 大模型 API 配置

OpenClaw 支持多种大模型提供商：
- OpenAI
- Anthropic Claude
- 阿里云百炼
- Azure OpenAI
- Google Gemini

请根据您的选择配置相应的 API 密钥。

### 服务启动失败

检查日志文件获取详细信息：
- **Windows**：`%USERPROFILE%\.openclaw\logs`
- **macOS/Linux**：`~/.openclaw/logs`

## 升级 OpenClaw

```bash
# Windows
openclaw update

# macOS/Linux
openclaw update
```

## 卸载 OpenClaw

```bash
# Windows
openclaw uninstall

# macOS/Linux
openclaw uninstall
```

## 贡献

欢迎提交 Issue 和 Pull Request 来改进这个项目！

## 许可证

MIT License

## 相关链接

- [OpenClaw 官方网站](https://openclaw.ai)
- [OpenClaw GitHub 仓库](https://github.com/openclaw/openclaw)
- [OpenClaw 文档](https://docs.openclaw.ai)