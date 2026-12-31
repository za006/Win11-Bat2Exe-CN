# Win11-Bat2Exe-CN Windows 11 原生封装向导（全中文三步版）
<img width="600" height="340" alt="10171231" src="https://github.com/user-attachments/assets/8dfc2364-17a5-4fb7-a2d4-c3457c98d7d6" />

IExpress-CN-Wizard Windows 11 原生 64 位 IExpress 全中文ui交互三步封装向导（支持 .bat/.cmd/.ps1 一键转独立 .exe） 2026ai初版本不会更新自行fork修改

基于 PowerShell 7 开发的轻量化全中文三步封装向导，底层直接调用 Windows 11 系统自带的原生 64 位 C:\Windows\System32\iexpress.exe 引擎，告别繁琐的多步英文向导与老旧 XP 32 位内核的路径重定向隐患。

核心特点

• 全中文现代三步向导：精简官方冗余步骤，只需「选脚本 -> 设权限与窗口 -> 确认生成」三步完成封装。
• 100% 系统原生 64 位内核：直接调用本机 System32\iexpress.exe，无第三方壳注入，纯净零误报。
• 自动配置管理员提权：支持一键写入 RUNASADMIN 兼容属性，系统维护、组策略清理类脚本生成后可直接双击运行。
• 高分屏 DPI 适配：宽幅界面设计，兼容 125% / 150% 笔记本高分屏缩放。

使用方法

1. 方式一（直接运行独立版）：前往右侧 Releases 下载 Win11-IExpress-Wizard.exe 双击运行。
2. 方式二（源码运行）：在 Windows 11 下使用 PowerShell 7（pwsh）或 MinISE 打开 Win11-IExpress-Wizard.ps1 运行即可。
