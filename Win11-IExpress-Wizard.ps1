Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

[System.Windows.Forms.Application]::EnableVisualStyles()

# 创建主窗口
$form = New-Object System.Windows.Forms.Form
$form.Text = "Windows 原生封装向导 (纯 PS7 版 · Win11 64位内核)"
$form.ClientSize = New-Object System.Drawing.Size(820, 420)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false
$form.Font = New-Object System.Drawing.Font("微软雅黑", 10)

$script:currentPage = 0
$pages = @()

# 底部导航栏
$navPanel = New-Object System.Windows.Forms.Panel
$navPanel.Dock = "Bottom"
$navPanel.Height = 62
$navPanel.BackColor = [System.Drawing.Color]::FromArgb(245, 245, 245)

$btnPrev = New-Object System.Windows.Forms.Button
$btnPrev.Text = "< 上一步"
$btnPrev.Size = New-Object System.Drawing.Size(115, 36)
$btnPrev.Location = New-Object System.Drawing.Point(525, 13)
$btnPrev.Enabled = $false

$btnNext = New-Object System.Windows.Forms.Button
$btnNext.Text = "下一步 >"
$btnNext.Size = New-Object System.Drawing.Size(150, 36)
$btnNext.Location = New-Object System.Drawing.Point(650, 13)
$btnNext.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
$btnNext.ForeColor = [System.Drawing.Color]::White
$btnNext.FlatStyle = "Flat"

$navPanel.Controls.AddRange(@($btnPrev, $btnNext))
$form.Controls.Add($navPanel)

# ================= 第1步：选择源文件与模式切换 =================
$p1 = New-Object System.Windows.Forms.Panel
$p1.Dock = "Fill"

$lblHead1 = New-Object System.Windows.Forms.Label
$lblHead1.Text = "第一步：选择要封装的脚本文件"
$lblHead1.Font = New-Object System.Drawing.Font("微软雅黑", 12, [System.Drawing.FontStyle]::Bold)
$lblHead1.AutoSize = $true
$lblHead1.Location = New-Object System.Drawing.Point(30, 20)

$gbMode = New-Object System.Windows.Forms.GroupBox
$gbMode.Text = "选择脚本封装模式"
$gbMode.Location = New-Object System.Drawing.Point(30, 58)
$gbMode.Size = New-Object System.Drawing.Size(760, 92)

$rbModeBat = New-Object System.Windows.Forms.RadioButton
$rbModeBat.Text = "批处理模式 (.bat / .cmd) —— 调用系统 cmd /c 执行"
$rbModeBat.Location = New-Object System.Drawing.Point(20, 26)
$rbModeBat.AutoSize = $true
$rbModeBat.Checked = $true

$rbModePs1 = New-Object System.Windows.Forms.RadioButton
$rbModePs1.Text = "PowerShell 7 模式 (.ps1) —— 调用 pwsh 执行（支持自我套娃封装）"
$rbModePs1.Location = New-Object System.Drawing.Point(20, 56)
$rbModePs1.AutoSize = $true

$gbMode.Controls.AddRange(@($rbModeBat, $rbModePs1))

$lblSub1 = New-Object System.Windows.Forms.Label
$lblSub1.Text = "请点击右侧「浏览...」选择脚本，或直接将文件路径粘贴到下方输入框内："
$lblSub1.AutoSize = $true
$lblSub1.Location = New-Object System.Drawing.Point(30, 168)
$lblSub1.ForeColor = [System.Drawing.Color]::DimGray

$txtBatPath = New-Object System.Windows.Forms.TextBox
$txtBatPath.Location = New-Object System.Drawing.Point(30, 202)
$txtBatPath.Size = New-Object System.Drawing.Size(660, 30)

$btnBrowse = New-Object System.Windows.Forms.Button
$btnBrowse.Text = "浏览..."
$btnBrowse.Location = New-Object System.Drawing.Point(700, 200)
$btnBrowse.Size = New-Object System.Drawing.Size(90, 32)

$p1.Controls.AddRange(@($lblHead1, $gbMode, $lblSub1, $txtBatPath, $btnBrowse))
$pages += $p1
$form.Controls.Add($p1)

# ================= 第2步：运行行为与权限 =================
$p2 = New-Object System.Windows.Forms.Panel
$p2.Dock = "Fill"
$p2.Visible = $false

$lblHead2 = New-Object System.Windows.Forms.Label
$lblHead2.Text = "第二步：设置运行窗口与权限行为"
$lblHead2.Font = New-Object System.Drawing.Font("微软雅黑", 12, [System.Drawing.FontStyle]::Bold)
$lblHead2.AutoSize = $true
$lblHead2.Location = New-Object System.Drawing.Point(30, 25)

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = "程序内部名称："
$lblTitle.AutoSize = $true
$lblTitle.Location = New-Object System.Drawing.Point(30, 74)

# 修复：右移至 X=175 并调整宽度为 615，彻底留出标签空间防止遮挡文字
$txtTitle = New-Object System.Windows.Forms.TextBox
$txtTitle.Location = New-Object System.Drawing.Point(175, 70)
$txtTitle.Size = New-Object System.Drawing.Size(615, 30)

$gbWin = New-Object System.Windows.Forms.GroupBox
$gbWin.Text = "运行时的控制台黑框显示方式"
$gbWin.Location = New-Object System.Drawing.Point(30, 118)
$gbWin.Size = New-Object System.Drawing.Size(760, 95)

$rbShowNormal = New-Object System.Windows.Forms.RadioButton
$rbShowNormal.Text = "正常显示黑框（推荐封装 .bat 清理脚本时使用，方便查看过程日志）"
$rbShowNormal.Location = New-Object System.Drawing.Point(20, 30)
$rbShowNormal.AutoSize = $true
$rbShowNormal.Checked = $true

$rbShowHidden = New-Object System.Windows.Forms.RadioButton
$rbShowHidden.Text = "完全静默隐藏（推荐封装图形界面 .ps1 脚本时使用，不弹出多余黑框）"
$rbShowHidden.Location = New-Object System.Drawing.Point(20, 60)
$rbShowHidden.AutoSize = $true

$gbWin.Controls.AddRange(@($rbShowNormal, $rbShowHidden))

$chkAdmin = New-Object System.Windows.Forms.CheckBox
$chkAdmin.Text = "自动配置为「以管理员身份运行」（系统/组策略清理必选）"
$chkAdmin.Location = New-Object System.Drawing.Point(30, 230)
$chkAdmin.AutoSize = $true
$chkAdmin.Checked = $true

$chkHideProgress = New-Object System.Windows.Forms.CheckBox
$chkHideProgress.Text = "隐藏自解压进度条动画（运行体验更像原生正规软件）"
$chkHideProgress.Location = New-Object System.Drawing.Point(30, 265)
$chkHideProgress.AutoSize = $true
$chkHideProgress.Checked = $true

$p2.Controls.AddRange(@($lblHead2, $lblTitle, $txtTitle, $gbWin, $chkAdmin, $chkHideProgress))
$pages += $p2
$form.Controls.Add($p2)

# ================= 第3步：输出路径与生成 =================
$p3 = New-Object System.Windows.Forms.Panel
$p3.Dock = "Fill"
$p3.Visible = $false

$lblHead3 = New-Object System.Windows.Forms.Label
$lblHead3.Text = "第三步：确认输出路径并开始生成"
$lblHead3.Font = New-Object System.Drawing.Font("微软雅黑", 12, [System.Drawing.FontStyle]::Bold)
$lblHead3.AutoSize = $true
$lblHead3.Location = New-Object System.Drawing.Point(30, 25)

$lblSub3 = New-Object System.Windows.Forms.Label
$lblSub3.Text = "最终生成的独立 64 位 EXE 保存位置："
$lblSub3.AutoSize = $true
$lblSub3.Location = New-Object System.Drawing.Point(30, 68)
$lblSub3.ForeColor = [System.Drawing.Color]::DimGray

$txtOutPath = New-Object System.Windows.Forms.TextBox
$txtOutPath.Location = New-Object System.Drawing.Point(30, 108)
$txtOutPath.Size = New-Object System.Drawing.Size(660, 30)

$btnSaveAs = New-Object System.Windows.Forms.Button
$btnSaveAs.Text = "更改..."
$btnSaveAs.Location = New-Object System.Drawing.Point(700, 106)
$btnSaveAs.Size = New-Object System.Drawing.Size(90, 32)

$lblNote = New-Object System.Windows.Forms.Label
$lblNote.Text = "提示：点击右下角「开始生成 EXE」后，将直接调用本机原生 64 位`nC:\Windows\System32\iexpress.exe 引擎无损封装，生成后自动清理临时文件。"
$lblNote.AutoSize = $true
$lblNote.Location = New-Object System.Drawing.Point(30, 165)
$lblNote.ForeColor = [System.Drawing.Color]::Teal

$p3.Controls.AddRange(@($lblHead3, $lblSub3, $txtOutPath, $btnSaveAs, $lblNote))
$pages += $p3
$form.Controls.Add($p3)

# ================= 逻辑与事件绑定 =================
$rbModePs1.Add_CheckedChanged({
    if ($rbModePs1.Checked) {
        $rbShowHidden.Checked = $true
    } else {
        $rbShowNormal.Checked = $true
    }
})

$LoadBatFile = {
    param([string]$path)
    $cleanPath = $path.Trim('"')
    $txtBatPath.Text = $cleanPath
    if (Test-Path $cleanPath) {
        $name = [System.IO.Path]::GetFileNameWithoutExtension($cleanPath)
        $dir = [System.IO.Path]::GetDirectoryName($cleanPath)
        $ext = [System.IO.Path]::GetExtension($cleanPath).ToLower()
        $txtTitle.Text = $name
        $txtOutPath.Text = Join-Path $dir "$name.exe"
        if ($ext -eq ".ps1") {
            $rbModePs1.Checked = $true
        } else {
            $rbModeBat.Checked = $true
        }
    }
}

$btnBrowse.Add_Click({
    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.AutoUpgradeEnabled = $false
    if ($rbModePs1.Checked) {
        $ofd.Filter = "PowerShell 脚本 (*.ps1)|*.ps1|批处理脚本 (*.bat;*.cmd)|*.bat;*.cmd|所有文件 (*.*)|*.*"
    } else {
        $ofd.Filter = "批处理脚本 (*.bat;*.cmd)|*.bat;*.cmd|PowerShell 脚本 (*.ps1)|*.ps1|所有文件 (*.*)|*.*"
    }
    if ($ofd.ShowDialog($form) -eq "OK") { & $LoadBatFile $ofd.FileName }
})

$btnSaveAs.Add_Click({
    $sfd = New-Object System.Windows.Forms.SaveFileDialog
    $sfd.AutoUpgradeEnabled = $false
    $sfd.Filter = "可执行程序 (*.exe)|*.exe"
    $sfd.FileName = [System.IO.Path]::GetFileName($txtOutPath.Text)
    if ($sfd.ShowDialog($form) -eq "OK") { $txtOutPath.Text = $sfd.FileName }
})

$ShowPage = {
    param([int]$index)
    $script:currentPage = $index
    for ($i = 0; $i -lt $pages.Count; $i++) {
        $pages[$i].Visible = ($i -eq $index)
    }
    $btnPrev.Enabled = ($index -gt 0)
    if ($index -eq ($pages.Count - 1)) {
        $btnNext.Text = "开始生成 EXE"
    } else {
        $btnNext.Text = "下一步 >"
    }
}

$BuildExe = {
    $batPath = $txtBatPath.Text.Trim('"')
    $exePath = $txtOutPath.Text.Trim('"')
    $dir = ([System.IO.Path]::GetDirectoryName($batPath)) + "\"
    $fileName = [System.IO.Path]::GetFileName($batPath)

    $tempDir = [System.IO.Path]::GetTempPath()
    $sedName = "pkg_" + [Guid]::NewGuid().ToString("N").Substring(0, 8) + ".sed"
    $sedPath = Join-Path $tempDir $sedName

    $showWindow = if ($rbShowHidden.Checked) { 1 } else { 0 }
    $hideAnim = if ($chkHideProgress.Checked) { 1 } else { 0 }

    $launchCmd = if ($rbModePs1.Checked) {
        "pwsh.exe -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$fileName`""
    } else {
        "cmd /c `"$fileName`""
    }

    $sedContent = @"
[Version]
Class=IEXPRESS
SEDVersion=3
[Options]
PackagePurpose=InstallApp
ShowInstallProgramWindow=$showWindow
HideExtractAnimation=$hideAnim
UseLongFileName=1
InsideCompressed=0
CAB_FixedSize=0
CAB_ResvCodeSigning=0
RebootMode=N
InstallPrompt=%InstallPrompt%
DisplayLicense=%DisplayLicense%
FinishMessage=%FinishMessage%
TargetName=%TargetName%
FriendlyName=%FriendlyName%
AppLaunched=%AppLaunched%
PostInstallCmd=%PostInstallCmd%
AdminQuietInstCmd=%AdminQuietInstCmd%
UserQuietInstCmd=%UserQuietInstCmd%
SourceFiles=SourceFiles
[Strings]
InstallPrompt=
DisplayLicense=
FinishMessage=
TargetName=$exePath
FriendlyName=$($txtTitle.Text)
AppLaunched=$launchCmd
PostInstallCmd=<None>
AdminQuietInstCmd=
UserQuietInstCmd=
FILE0="$fileName"
[SourceFiles]
SourceFiles0=$dir
[SourceFiles0]
%FILE0%=
"@

    [System.IO.File]::WriteAllText($sedPath, $sedContent, [System.Text.Encoding]::Unicode)

    $sysIExpress = Join-Path $env:WINDIR "System32\iexpress.exe"
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $sysIExpress
    $psi.WorkingDirectory = $tempDir
    $psi.Arguments = "/N $sedName"
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true

    $proc = [System.Diagnostics.Process]::Start($psi)
    $proc.WaitForExit()
    Remove-Item -Path $sedPath -Force -ErrorAction SilentlyContinue

    if (Test-Path $exePath) {
        if ($chkAdmin.Checked) {
            $regPath = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
            if (-not (Test-Path $regPath)) { New-Item -Path $regPath -Force | Out-Null }
            Set-ItemProperty -Path $regPath -Name $exePath -Value "~ RUNASADMIN"
        }
        $res = [System.Windows.Forms.MessageBox]::Show($form, "封装成功！`n已生成 64 位原生程序：`n$exePath`n`n是否立即打开所在文件夹？", "完成", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Information)
        if ($res -eq "Yes") {
            Start-Process "explorer.exe" -ArgumentList "/select,`"$exePath`""
        }
    } else {
        [System.Windows.Forms.MessageBox]::Show($form, "生成失败，请确保输出路径有写入权限且不含特殊符号。", "错误", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
    }
}

$btnPrev.Add_Click({
    if ($script:currentPage -gt 0) { & $ShowPage ($script:currentPage - 1) }
})

$btnNext.Add_Click({
    if ($script:currentPage -eq 0) {
        $cleanInput = $txtBatPath.Text.Trim('"')
        if (-not (Test-Path $cleanInput)) {
            [System.Windows.Forms.MessageBox]::Show($form, "请先选择一个有效的脚本文件 (.bat / .cmd / .ps1)！", "提示", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)
            return
        }
        if ([string]::IsNullOrWhiteSpace($txtOutPath.Text)) { & $LoadBatFile $cleanInput }
        & $ShowPage 1
    } elseif ($script:currentPage -eq 1) {
        & $ShowPage 2
    } elseif ($script:currentPage -eq 2) {
        & $BuildExe
    }
})

[void]$form.ShowDialog()

