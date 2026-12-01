# Turn Off Screen - turn the display off without locking the workstation.
# Uses the Win32 API only. No background process, no network, no registry writes.

Add-Type -Namespace Win32 -Name User32 -MemberDefinition '[DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);'

# WM_SYSCOMMAND (0x0112) + SC_MONITORPOWER (0xF170) + lParam 2 = power off the display
# lParam 1 = low power, -1 = turn the display back on
[Win32.User32]::SendMessage([IntPtr]0xffff, 0x0112, 0xf170, 2)
