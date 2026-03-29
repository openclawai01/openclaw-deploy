#!/usr/bin/env pwsh

# OpenClaw 一键安装脚本（Windows 版）
# 版本：1.0.0
# 日期：2026-03-28

# 设置脚本执行策略
Set-ExecutionPolicy Bypass -Scope Process -Force

# 颜色配置
$GREEN = "[32m"
$YELLOW = "[33m"
$RED = "[31m"
$BLUE = "[34m"
$RESET = "[0m"

# 打印欢迎信息
Write-Host "$GREEN===========================================$RESET"
Write-Host "$GREEN    OpenClaw 一键安装工具（Windows 版）    $RESET"
Write-Host "$GREEN===========================================$RESET"
Write-Host ""

# 检查系统版本
Write-Host "$BLUE[1/5] 检查系统环境...$RESET"
try {
    $osVersion = (Get-WmiObject -Class Win32_OperatingSystem).Version
    $osMajor = [int]$osVersion.Split('.')[0]
    $osMinor = [int]$osVersion.Split('.')[1]
    
    if ($osMajor -lt 10) {
        Write-Host "$RED错误：Windows 版本过低，需要 Windows 10 或更高版本$RESET"
        exit 1
    }
    Write-Host "$GREEN✓ 系统版本检查通过：Windows $osMajor.$osMinor$RESET"
} catch {
    Write-Host "$RED错误：无法检查系统版本$RESET"
    exit 1
}

# 检查 PowerShell 版本
$psVersion = $PSVersionTable.PSVersion.Major
if ($psVersion -lt 5) {
    Write-Host "$RED错误：PowerShell 版本过低，需要 PowerShell 5.0 或更高版本$RESET"
    exit 1
}
Write-Host "$GREEN✓ PowerShell 版本检查通过：$psVersion.0$RESET"

# 检查并安装 Node.js
Write-Host ""
Write-Host "$BLUE[2/5] 检查 Node.js 环境...$RESET"
try {
    $nodeVersion = node --version 2>$null
    if (-not $nodeVersion) {
        Write-Host "$YELLOWNode.js 未安装，正在下载并安装...$RESET"
        
        # 检测网络环境，选择镜像源
        $mirror = "https://nodejs.org"
        try {
            $ping = Test-Connection -ComputerName "nodejs.org" -Count 1 -Quiet -ErrorAction SilentlyContinue
            if (-not $ping) {
                Write-Host "$YELLOW检测到网络连接较慢，使用国内镜像源...$RESET"
                $mirror = "https://npmmirror.com"
            }
        } catch {
            Write-Host "$YELLOW网络检测失败，使用国内镜像源...$RESET"
            $mirror = "https://npmmirror.com"
        }
        
        # 下载 Node.js 22 LTS
        $nodeUrl = "$mirror/mirrors/node/v22.10.0/node-v22.10.0-x64.msi"
        $nodeInstaller = "$env:TEMP\node-v22.10.0-x64.msi"
        
        Write-Host "$BLUE正在从 $mirror 下载 Node.js 22.10.0...$RESET"
        Invoke-WebRequest -Uri $nodeUrl -OutFile $nodeInstaller
        
        Write-Host "$BLUE正在安装 Node.js...$RESET"
        Start-Process -FilePath "msiexec.exe" -ArgumentList "/i $nodeInstaller /qn /norestart" -Wait
        
        # 清理安装文件
        Remove-Item $nodeInstaller -Force
        
        # 刷新环境变量
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        
        $nodeVersion = node --version 2>$null
        if (-not $nodeVersion) {
            Write-Host "$RED错误：Node.js 安装失败$RESET"
            exit 1
        }
    }
    
    $nodeVersion = $nodeVersion.Trim()
    $nodeMajor = [int]$nodeVersion.Substring(1).Split('.')[0]
    
    if ($nodeMajor -lt 20) {
        Write-Host "$YELLOWNode.js 版本过低（$nodeVersion），需要 20.0.0 或更高版本$RESET"
        Write-Host "$BLUE正在更新 Node.js...$RESET"
        
        # 检测网络环境，选择镜像源
        $mirror = "https://nodejs.org"
        try {
            $ping = Test-Connection -ComputerName "nodejs.org" -Count 1 -Quiet -ErrorAction SilentlyContinue
            if (-not $ping) {
                $mirror = "https://npmmirror.com"
            }
        } catch {
            $mirror = "https://npmmirror.com"
        }
        
        # 下载并安装最新版本
        $nodeUrl = "$mirror/mirrors/node/v22.10.0/node-v22.10.0-x64.msi"
        $nodeInstaller = "$env:TEMP\node-v22.10.0-x64.msi"
        
        Invoke-WebRequest -Uri $nodeUrl -OutFile $nodeInstaller
        Start-Process -FilePath "msiexec.exe" -ArgumentList "/i $nodeInstaller /qn /norestart" -Wait
        Remove-Item $nodeInstaller -Force
        
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        $nodeVersion = node --version 2>$null
    } else {
        Write-Host "$GREEN✓ Node.js 版本检查通过：$nodeVersion$RESET"
        Write-Host "$YELLOW提示：当前版本为 $nodeVersion，如果安装 OpenClaw 失败，将自动升级到 22.x 版本$RESET"
    }
    
    # 配置 npm 国内镜像
    Write-Host "$BLUE配置 npm 国内镜像源...$RESET"
    try {
        npm config set registry https://registry.npmmirror.com
        Write-Host "$GREEN✓ npm 镜像源配置成功$RESET"
    } catch {
        Write-Host "$YELLOW警告：npm 镜像源配置失败：$($_.Exception.Message)$RESET"
    }
} catch {
    Write-Host "$RED错误：Node.js 检查失败：$($_.Exception.Message)$RESET"
    exit 1
}

# 安装 OpenClaw
Write-Host ""
Write-Host "$BLUE[3/5] 安装 OpenClaw...$RESET"
try {
    Write-Host "$BLUE正在下载并安装 OpenClaw...$RESET"
    
    # 使用官方安装脚本
    iwr -useb https://open-claw.org.cn/install-cn.ps1 | iex
    
    # 检查安装是否成功
    $openclawVersion = openclaw --version 2>$null
    if (-not $openclawVersion) {
        Write-Host "$YELLOWOpenClaw 安装失败，可能是 Node.js 版本问题，尝试升级到 22.x 版本...$RESET"
        
        # 检测网络环境，选择镜像源
        $mirror = "https://nodejs.org"
        try {
            $ping = Test-Connection -ComputerName "nodejs.org" -Count 1 -Quiet -ErrorAction SilentlyContinue
            if (-not $ping) {
                $mirror = "https://npmmirror.com"
            }
        } catch {
            $mirror = "https://npmmirror.com"
        }
        
        # 下载并安装 Node.js 22 LTS
        $nodeUrl = "$mirror/mirrors/node/v22.10.0/node-v22.10.0-x64.msi"
        $nodeInstaller = "$env:TEMP\node-v22.10.0-x64.msi"
        
        Write-Host "$BLUE正在从 $mirror 下载 Node.js 22.10.0...$RESET"
        Invoke-WebRequest -Uri $nodeUrl -OutFile $nodeInstaller
        
        Write-Host "$BLUE正在安装 Node.js...$RESET"
        Start-Process -FilePath "msiexec.exe" -ArgumentList "/i $nodeInstaller /qn /norestart" -Wait
        
        # 清理安装文件
        Remove-Item $nodeInstaller -Force
        
        # 刷新环境变量
        $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
        
        # 重新安装 OpenClaw
        Write-Host "$BLUE重新安装 OpenClaw...$RESET"
        iwr -useb https://open-claw.org.cn/install-cn.ps1 | iex
        
        # 再次检查安装是否成功
        $openclawVersion = openclaw --version 2>$null
        if (-not $openclawVersion) {
            Write-Host "$RED错误：OpenClaw 安装失败$RESET"
            exit 1
        }
    }
    
    Write-Host "$GREEN✓ OpenClaw 安装成功：$openclawVersion$RESET"
} catch {
    Write-Host "$YELLOW警告：OpenClaw 安装失败，尝试升级 Node.js 版本...$RESET"
    
    # 检测网络环境，选择镜像源
    $mirror = "https://nodejs.org"
    try {
        $ping = Test-Connection -ComputerName "nodejs.org" -Count 1 -Quiet -ErrorAction SilentlyContinue
        if (-not $ping) {
            $mirror = "https://npmmirror.com"
        }
    } catch {
        $mirror = "https://npmmirror.com"
    }
    
    # 下载并安装 Node.js 22 LTS
    $nodeUrl = "$mirror/mirrors/node/v22.10.0/node-v22.10.0-x64.msi"
    $nodeInstaller = "$env:TEMP\node-v22.10.0-x64.msi"
    
    Write-Host "$BLUE正在从 $mirror 下载 Node.js 22.10.0...$RESET"
    Invoke-WebRequest -Uri $nodeUrl -OutFile $nodeInstaller
    
    Write-Host "$BLUE正在安装 Node.js...$RESET"
    Start-Process -FilePath "msiexec.exe" -ArgumentList "/i $nodeInstaller /qn /norestart" -Wait
    
    # 清理安装文件
    Remove-Item $nodeInstaller -Force
    
    # 刷新环境变量
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    
    # 重新安装 OpenClaw
    Write-Host "$BLUE重新安装 OpenClaw...$RESET"
    iwr -useb https://open-claw.org.cn/install-cn.ps1 | iex
    
    # 检查安装是否成功
    $openclawVersion = openclaw --version 2>$null
    if (-not $openclawVersion) {
        Write-Host "$RED错误：OpenClaw 安装失败：$($_.Exception.Message)$RESET"
        exit 1
    }
    
    Write-Host "$GREEN✓ OpenClaw 安装成功：$openclawVersion$RESET"
}

# 配置大模型 API
Write-Host ""
Write-Host "$BLUE[4/5] 配置大模型 API...$RESET"
try {
    Write-Host "$YELLOW⚠️  安全提示：API 密钥将被安全存储在本地配置文件中$RESET"
    Write-Host "$YELLOW   请勿将配置文件分享给他人，避免 API 密钥泄露$RESET"
    Write-Host ""
    Write-Host "$BLUE请选择大模型提供商：$RESET"
    Write-Host "1. OpenAI"
    Write-Host "2. Anthropic Claude"
    Write-Host "3. 阿里云百炼"
    Write-Host "4. Azure OpenAI"
    Write-Host "5. Google Gemini"
    Write-Host "6. 暂不配置（推荐：稍后在控制台中手动配置）"
    
    $choice = Read-Host "请输入选项编号（1-6）"
    
    if ($choice -ne "6") {
        # 确认用户是否要继续配置
        Write-Host ""
        Write-Host "$YELLOW⚠️  确认：您确定要在此脚本中配置 API 密钥吗？$RESET"
        Write-Host "$YELLOW   为了安全起见，建议稍后在 OpenClaw 控制台中手动配置。$RESET"
        $confirm = Read-Host "是否继续配置？(Y/N，默认 N)"
        
        if ($confirm -ne "Y" -and $confirm -ne "y") {
            Write-Host "$YELLOW已取消 API 配置，可稍后在控制台中设置$RESET"
        } else {
            $apiKey = Read-Host -AsSecureString "请输入 API 密钥（输入时不会显示）"
            $apiKeyPlain = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto([System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($apiKey))
            
            # 验证 API 密钥格式
            if ([string]::IsNullOrWhiteSpace($apiKeyPlain)) {
                Write-Host "$RED错误：API 密钥不能为空$RESET"
            } else {
                $provider = ""
                switch ($choice) {
                    "1" { $provider = "openai" }
                    "2" { $provider = "anthropic" }
                    "3" { $provider = "aliyun" }
                    "4" { $provider = "azure" }
                    "5" { $provider = "google" }
                }
                
                # 配置 API
                openclaw config set llm.provider $provider
                openclaw config set llm.apiKey $apiKeyPlain
                
                # 清除明文密钥
                $apiKeyPlain = $null
                [System.GC]::Collect()
                
                Write-Host "$GREEN✓ 大模型 API 配置成功$RESET"
                Write-Host "$YELLOW⚠️  提示：API 密钥已存储在本地配置文件中，请勿泄露$RESET"
            }
        }
    } else {
        Write-Host "$YELLOW跳过 API 配置，可稍后在控制台中设置$RESET"
        Write-Host "$BLUE   访问 http://localhost:18789/settings 进行配置$RESET"
    }
} catch {
    Write-Host "$YELLOW警告：API 配置失败，可稍后在控制台中设置：$($_.Exception.Message)$RESET"
}

# 检查管理员权限
function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# 启动 OpenClaw 服务
Write-Host ""
Write-Host "$BLUE[5/5] 启动 OpenClaw 服务...$RESET"
try {
    # 检查管理员权限
    $isAdmin = Test-Administrator
    if (-not $isAdmin) {
        Write-Host "$YELLOW⚠️  警告：当前未以管理员身份运行$RESET"
        Write-Host "$YELLOW   某些功能可能需要管理员权限才能正常工作$RESET"
        Write-Host ""
        $continue = Read-Host "是否继续尝试启动服务？(Y/N，默认 Y)"
        if ($continue -eq "N" -or $continue -eq "n") {
            Write-Host "$YELLOW已取消服务启动$RESET"
            Write-Host "$BLUE   请右键点击 PowerShell，选择'以管理员身份运行'后重试$RESET"
            exit 0
        }
    }
    
    Write-Host "$BLUE正在启动 OpenClaw 服务...$RESET"
    
    # 启动服务
    openclaw start
    
    # 等待服务启动
    Start-Sleep -Seconds 5
    
    # 检查服务状态
    $status = openclaw status 2>$null
    if ($status -like "*running*" -or $status -like "*active*" -or $status -like "*started*") {
        Write-Host "$GREEN✓ OpenClaw 服务启动成功$RESET"
    } else {
        Write-Host "$YELLOW警告：服务状态检查失败，可能需要手动启动$RESET"
        if (-not $isAdmin) {
            Write-Host "$YELLOW   建议：以管理员身份运行 PowerShell，然后执行 'openclaw start'$RESET"
        }
    }
} catch {
    Write-Host "$YELLOW警告：服务启动失败，可能需要手动启动：$($_.Exception.Message)$RESET"
    if (-not $isAdmin) {
        Write-Host "$YELLOW   建议：以管理员身份运行 PowerShell，然后执行 'openclaw start'$RESET"
    }
}

# 显示完成信息
Write-Host ""
Write-Host "$GREEN===========================================$RESET"
Write-Host "$GREEN          安装完成！$RESET"
Write-Host "$GREEN===========================================$RESET"
Write-Host ""
Write-Host "$BLUE访问地址：$GREENhttp://localhost:18789$RESET"
Write-Host "$BLUE服务管理：$GREENopenclaw start/stop/restart/status$RESET"
Write-Host "$BLUE配置管理：$GREENhttp://localhost:18789/settings$RESET"
Write-Host ""
Write-Host "$YELLOW提示：如果服务未自动启动，请运行 'openclaw start' 手动启动$RESET"
Write-Host ""
Write-Host "$GREEN🎉 OpenClaw 已成功部署！$RESET"
