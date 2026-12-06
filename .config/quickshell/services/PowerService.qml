pragma Singleton
pragma ComponentBehavior: Bound

import QtQml
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

Singleton {
    id: root

    readonly property string activeAction: internal.activeAction
    readonly property bool busy: phase !== "idle"
    readonly property real flushProgress: internal.maxFlushChecks > 0 ? Math.min(1, internal.flushChecks / internal.maxFlushChecks) : 0
    readonly property int openWindowCount: openWindows.length
    readonly property var openWindows: ToplevelManager.toplevels.values
    readonly property string phase: internal.phase

    function beginGracefulAction(actionId: string): void {
        if (busy)
            return;

        internal.activeAction = actionId;
        internal.phase = "closing";
        internal.flushChecks = 0;

        // Close every open window via Wayland's toplevel close request instead of
        // sending SIGTERM directly so interactive apps (such as Emacs with unsaved
        // buffers) stay open and prompt the user.
        // Note: for Chromium-based browsers (Helium, Chrome, etc.) with multiple
        // open windows, closing windows one by one via toplevel.close() can cause
        // session restore to remember only the last closed window. If multiple
        // browser windows are used regularly, sending SIGTERM to the browser process
        // while Hyprland is still alive quits all browser windows together cleanly
        // (at the cost of skipping page beforeunload dialogs).
        const windows = [...ToplevelManager.toplevels.values];
        for (const toplevel of windows) {
            if (toplevel !== null && toplevel !== undefined)
                toplevel.close();
        }

        if (windows.length === 0)
            internal.beginFlushing();
        else
            autoFocusTimer.restart();
    }
    function cancel(): void {
        autoFocusTimer.stop();
        flushPollTimer.stop();
        browserCheckProcess.running = false;
        internal.activeAction = "";
        internal.phase = "idle";
        internal.flushChecks = 0;
    }
    function focusWindow(toplevel): void {
        if (toplevel !== null && toplevel !== undefined)
            toplevel.activate();
    }
    function forceNow(): void {
        const action = internal.activeAction;
        cancel();
        internal.executeImmediate(action);
    }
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
        case "reboot":
        case "shutdown":
            beginGracefulAction(actionId);
            break;
        }
    }
    function shutdown(): void {
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }
    function suspend(): void {
        Quickshell.execDetached(["systemctl", "suspend"]);
    }

    onOpenWindowCountChanged: {
        if (internal.phase === "closing" && openWindowCount === 0) {
            autoFocusTimer.stop();
            internal.beginFlushing();
        }
    }

    QtObject {
        id: internal

        property string activeAction: ""
        property int flushChecks: 0
        readonly property int maxFlushChecks: 15
        property string phase: "idle"

        function beginFlushing(): void {
            if (activeAction === "")
                return;

            phase = "flushing";
            flushChecks = 0;
            browserCheckProcess.running = true;
        }
        function executeImmediate(actionId: string): void {
            switch (actionId) {
            case "logout":
                root.logout();
                break;
            case "reboot":
                root.reboot();
                break;
            case "shutdown":
                root.shutdown();
                break;
            }
        }
    }

    Timer {
        id: autoFocusTimer

        interval: 900
        repeat: false

        onTriggered: {
            if (internal.phase === "closing" && root.openWindows.length > 0)
                root.focusWindow(root.openWindows[0]);
        }
    }

    Timer {
        id: flushPollTimer

        interval: 200
        repeat: false

        onTriggered: {
            if (internal.phase === "flushing")
                browserCheckProcess.running = true;
        }
    }

    Process {
        id: browserCheckProcess

        command: ["pgrep", "-x", "helium|chrome|chromium"]

        onExited: (exitCode, exitStatus) => {
            if (internal.phase !== "flushing")
                return;

            if (exitCode !== 0 || internal.flushChecks + 1 >= internal.maxFlushChecks) {
                const action = internal.activeAction;
                root.cancel();
                internal.executeImmediate(action);
                return;
            }

            internal.flushChecks += 1;
            flushPollTimer.restart();
        }
    }
}
