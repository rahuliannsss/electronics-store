$iniPath = "C:\ProgramData\MySQL\MySQL Server 8.0\my.ini"
$content = Get-Content $iniPath
$newContent = @()
foreach ($line in $content) {
    $newContent += $line
    if ($line.Trim() -eq "[mysqld]") {
        $newContent += "init-file=`"d:/Electronic_Store/mysql-init.txt`""
    }
}
Set-Content -Path $iniPath -Value $newContent
Stop-Service -Name "MySQL80" -Force
Start-Sleep -Seconds 2
Start-Service -Name "MySQL80"
Start-Sleep -Seconds 5
$content = Get-Content $iniPath
$newContent = @()
foreach ($line in $content) {
    if ($line.Trim() -ne "init-file=`"d:/Electronic_Store/mysql-init.txt`"") {
        $newContent += $line
    }
}
Set-Content -Path $iniPath -Value $newContent
Stop-Service -Name "MySQL80" -Force
Start-Sleep -Seconds 2
Start-Service -Name "MySQL80"
