#!/bin/bash

# OpenClaw 一键安装脚本（macOS/Linux 版）
# 版本：1.0.0
# 日期：2026-03-28

# 颜色配置
GREEN="\033[32m"
YELLOW="\033[33m"
RED="\033[31m"
BLUE="\033[34m"
RESET="\033[0m"

# 打印欢迎信息
echo -e "${GREEN}===========================================${RESET}"
echo -e "${GREEN}    OpenClaw 一键安装工具（macOS/Linux 版）    ${RESET}"
echo -e "${GREEN}===========================================${RESET}"
echo -e ""

# 检查系统环境
echo -e "${BLUE}[1/5] 检查系统环境...${RESET}"

# 检查操作系统
if [[ "$(uname)" == "Darwin" ]]; then
    OS="macOS"
    echo -e "${GREEN}✓ 操作系统：${OS}${RESET}"
elif [[ "$(uname)" == "Linux" ]]; then
    OS="Linux"
    echo -e "${GREEN}✓ 操作系统：${OS}${RESET}"
else
    echo -e "${RED}错误：不支持的操作系统${RESET}"
    exit 1
fi

# 检查 bash 版本
BASH_VERSION=$(bash --version | head -n 1 | cut -d ' ' -f 4 | cut -d '(' -f 1)
echo -e "${GREEN}✓ Bash 版本：${BASH_VERSION}${RESET}"

# 检查并安装 Node.js
echo -e ""
echo -e "${BLUE}[2/5] 检查 Node.js 环境...${RESET}"

if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    NODE_MAJOR=$(echo "$NODE_VERSION" | cut -d 'v' -f 2 | cut -d '.' -f 1)
    
    if [[ "$NODE_MAJOR" -lt 22 ]]; then
        echo -e "${YELLOW}Node.js 版本过低（${NODE_VERSION}），需要 22.0.0 或更高版本${RESET}"
        INSTALL_NODE="true"
    else
        echo -e "${GREEN}✓ Node.js 版本检查通过：${NODE_VERSION}${RESET}"
        INSTALL_NODE="false"
    fi
else
    echo -e "${YELLOW}Node.js 未安装，正在下载并安装...${RESET}"
    INSTALL_NODE="true"
fi

if [[ "$INSTALL_NODE" == "true" ]]; then
    if [[ "$OS" == "macOS" ]]; then
        # macOS 安装 Node.js
        echo -e "${BLUE}正在下载并安装 Node.js 22.10.0...${RESET}"
        curl -fsSL https://nodejs.org/dist/v22.10.0/node-v22.10.0.pkg -o /tmp/node-v22.10.0.pkg
        sudo installer -pkg /tmp/node-v22.10.0.pkg -target /
        rm /tmp/node-v22.10.0.pkg
    else
        # Linux 安装 Node.js
        echo -e "${BLUE}正在下载并安装 Node.js 22.10.0...${RESET}"
        curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
        sudo apt-get install -y nodejs
    fi
    
    # 检查安装是否成功
    if command -v node &> /dev/null; then
        NODE_VERSION=$(node --version)
        echo -e "${GREEN}✓ Node.js 安装成功：${NODE_VERSION}${RESET}"
    else
        echo -e "${RED}错误：Node.js 安装失败${RESET}"
        exit 1
    fi
fi

# 安装 OpenClaw
echo -e ""
echo -e "${BLUE}[3/5] 安装 OpenClaw...${RESET}"

echo -e "${BLUE}正在下载并安装 OpenClaw...${RESET}"

# 使用官方安装脚本
curl -fsSL https://openclaw.ai/install.sh | bash

# 检查安装是否成功
if command -v openclaw &> /dev/null; then
    OPENCLAW_VERSION=$(openclaw --version)
    echo -e "${GREEN}✓ OpenClaw 安装成功：${OPENCLAW_VERSION}${RESET}"
else
    echo -e "${RED}错误：OpenClaw 安装失败${RESET}"
    exit 1
fi

# 配置大模型 API
echo -e ""
echo -e "${BLUE}[4/5] 配置大模型 API...${RESET}"

echo -e "${YELLOW}请选择大模型提供商：${RESET}"
echo "1. OpenAI"
echo "2. Anthropic Claude"
echo "3. 阿里云百炼"
echo "4. Azure OpenAI"
echo "5. Google Gemini"
echo "6. 暂不配置"

read -p "请输入选项编号（1-6）：" choice

if [[ "$choice" != "6" ]]; then
    read -s -p "请输入 API 密钥：" api_key
    echo -e ""
    
    provider=""
    case "$choice" in
        1) provider="openai" ;;
        2) provider="anthropic" ;;
        3) provider="aliyun" ;;
        4) provider="azure" ;;
        5) provider="google" ;;
    esac
    
    # 配置 API
    openclaw config set llm.provider "$provider"
    openclaw config set llm.apiKey "$api_key"
    
    echo -e "${GREEN}✓ 大模型 API 配置成功${RESET}"
else
    echo -e "${YELLOW}跳过 API 配置，可稍后在控制台中设置${RESET}"
fi

# 启动 OpenClaw 服务
echo -e ""
echo -e "${BLUE}[5/5] 启动 OpenClaw 服务...${RESET}"

echo -e "${BLUE}正在启动 OpenClaw 服务...${RESET}"

# 启动服务
openclaw start

# 等待服务启动
sleep 5

# 检查服务状态
status=$(openclaw status 2>&1)
if [[ "$status" == *"running"* || "$status" == *"active"* || "$status" == *"started"* ]]; then
    echo -e "${GREEN}✓ OpenClaw 服务启动成功${RESET}"
else
    echo -e "${YELLOW}警告：服务状态检查失败，可能需要手动启动${RESET}"
fi

# 显示完成信息
echo -e ""
echo -e "${GREEN}===========================================${RESET}"
echo -e "${GREEN}          安装完成！${RESET}"
echo -e "${GREEN}===========================================${RESET}"
echo -e ""
echo -e "${BLUE}访问地址：${GREEN}http://localhost:18789${RESET}"
echo -e "${BLUE}服务管理：${GREEN}openclaw start/stop/restart/status${RESET}"
echo -e "${BLUE}配置管理：${GREEN}http://localhost:18789/settings${RESET}"
echo -e ""
echo -e "${YELLOW}提示：如果服务未自动启动，请运行 'openclaw start' 手动启动${RESET}"
echo -e ""
echo -e "${GREEN}🎉 OpenClaw 已成功部署！${RESET}"
