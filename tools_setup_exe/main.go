// Setup.exe - opens the settings window of the VPX VR Launcher, exactly like Setup.bat,
// but with its own icon and without a console window.
package main

import (
	"os"
	"os/exec"
	"path/filepath"
	"syscall"
	"unsafe"
)

func message(text string) {
	user32 := syscall.NewLazyDLL("user32.dll")
	box := user32.NewProc("MessageBoxW")
	t, _ := syscall.UTF16PtrFromString(text)
	c, _ := syscall.UTF16PtrFromString("VPX VR Launcher - Setup")
	box.Call(0, uintptr(unsafe.Pointer(t)), uintptr(unsafe.Pointer(c)), 0x10)
}

func main() {
	exe, err := os.Executable()
	if err != nil {
		message("Cannot find the program folder: " + err.Error())
		return
	}
	dir := filepath.Dir(exe)
	script := filepath.Join(dir, "launcher_setup.ps1")
	if _, err := os.Stat(script); err != nil {
		message("launcher_setup.ps1 was not found next to Setup.exe:\n" + dir)
		return
	}
	ps := filepath.Join(os.Getenv("SystemRoot"), "System32", "WindowsPowerShell", "v1.0", "powershell.exe")
	if _, err := os.Stat(ps); err != nil {
		ps = "powershell.exe"
	}
	cmd := exec.Command(ps, "-NoProfile", "-ExecutionPolicy", "Bypass", "-STA", "-WindowStyle", "Hidden", "-File", script)
	cmd.Dir = dir
	// CREATE_NO_WINDOW: PowerShell gets no console window. Do NOT set HideWindow: Windows would apply
	// SW_HIDE to the first window of the new process, and that is the setup window itself (v20 bug).
	cmd.SysProcAttr = &syscall.SysProcAttr{CreationFlags: 0x08000000}
	if err := cmd.Start(); err != nil {
		message("PowerShell could not be started: " + err.Error())
	}
}
