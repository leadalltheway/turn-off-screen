# Lock and Turn Off Screen - lock the workstation first, then turn the display off.
# Uses the Win32 API only. No background process, no network, no registry writes.

rundll32.exe user32.dll,LockWorkStation
Start-Sleep -Milliseconds 800

Add-Type -Namespace Win32 -Name User32 -MemberDefinition '[DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);'

# WM_SYSCOMMAND (0x0112) + SC_MONITORPOWER (0xF170) + lParam 2 = power off the display
[Win32.User32]::SendMessage([IntPtr]0xffff, 0x0112, 0xf170, 2)
