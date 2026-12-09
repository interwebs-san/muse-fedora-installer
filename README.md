# Muse — Fedora desktop installer

Unofficial community project — not affiliated with or endorsed by Meta.
It wraps the official Muse web app, nothing else.

A Fedora desktop entry for the Muse app — the personal AI agent you're
talking to right now.

## The honest part first

There is **no official Muse app for Linux**. Meta ships Mac, iOS, Android
and web only — the [download page](https://ai.meta.com/muse/download/)
lists macOS and mobile, and coverage of the launch confirms there is no
dedicated Windows or Linux app. The Mac app is itself just the web app
(<https://muse.ai>) in its own window. So this installer builds the same
thing for Fedora: a desktop entry that opens Muse in a standalone
Chrome/Chromium app window, with its own icon and taskbar entry.

It installs no native app, touches no account, and signs you in nowhere —
you sign in once in the window and the browser remembers you.

## What you need

- Fedora (written for 44/45) with **Google Chrome or Chromium**. If neither
  is installed: Chrome at <https://www.google.com/chrome/>, or
  `sudo dnf install chromium`.
- That is all. No sudo needed for the install itself.

## How to install

```bash
./install-muse-app.sh
```

What it does:

1. Finds Chrome or Chromium.
2. Tries to download Muse's icon from muse.ai (with a browser user-agent).
   muse.ai blocks plain downloads, so if that fails it uses a stock icon —
   the installer says so instead of failing.
3. Writes `~/.local/share/applications/muse.desktop`, which launches
   `<browser> --app=https://muse.ai --class=Muse`.

Then open **Muse** from the app menu and sign in once.

Useful options: `--check-only` shows the plan without changing anything;
`--uninstall` removes the desktop entry and the downloaded icon.

## What this is not

- **Not Muse Code.** Muse Code is Meta's separate CLI coding agent
  (`curl -fsSL https://dev.meta.ai/install.sh | bash`, installs a `muse`
  command). This installer is for the Muse chat app only.
- **Not an unofficial rebuild.** There are community Electron wrappers for
  Muse Code out there, but nothing official signs you into the personal
  Muse app on Linux, and installing a third-party app that asks for your
  Muse sign-in would be a bad idea. The wrapper here opens the official
  site and nothing else.

## Donate

This installer is free. If it saved you time and you want to say thanks,
you can buy O.G. a coffee:

- **Cash App:** $oginterwebs — <https://cash.app/$oginterwebs>

Hire O.G. for contract work at <https://oginterwebs.com>.

## Honest limits

- **No native app exists**, so this is a web wrapper — the same approach
  as the official Mac app, but without the Mac app's extras (menu-bar icon,
  quick chat, dictation, file-system access). Those are Mac-only features.
- **Notifications** are browser notifications, not system app
  notifications, and only arrive while the window is running.
- **The icon may be a stock icon.** If muse.ai blocks the download from
  your connection, the entry uses a generic icon. The app still works.
