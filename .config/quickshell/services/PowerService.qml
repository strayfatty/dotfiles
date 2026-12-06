pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Hyprland

Singleton {
    function lock(): void {
        Quickshell.execDetached(["hyprlock"]);
    }
    function logout(): void {
        Hyprland.dispatch("hl.dsp.exit()");
    }
    function reboot(): void {
        Quickshell.execDetached(["systemctl", "reboot"]);
    }
    function runAction(actionId: string): void {
        switch (actionId) {
        case "lock":
            lock();
            break;
        case "suspend":
            suspend();
            break;
        case "logout":
            logout();
            break;
        case "reboot":
            reboot();
            break;
        case "shutdown":
            shutdown();
            break;
        }
    }
    function shutdown(): void {
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }
    function suspend(): void {
        Quickshell.execDetached(["systemctl", "suspend"]);
    }
}
