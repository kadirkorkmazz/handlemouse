<div align="center">

<img src="assets/icon.png" width="128" alt="HandleMouse icon">

# HandleMouse

Logitech MX Master gestures, buttons and scrolling on macOS that also work over Universal Control.

[![Latest release](https://img.shields.io/github/v/release/kadirkorkmazz/handlemouse?label=release)](https://github.com/kadirkorkmazz/handlemouse/releases/latest)
[![Build](https://github.com/kadirkorkmazz/handlemouse/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/kadirkorkmazz/handlemouse/actions/workflows/build.yml)
[![MIT license](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

[![Download for macOS](assets/download.svg)](https://github.com/kadirkorkmazz/handlemouse/releases/latest/download/HandleMouse.zip)

macOS 13 or later · Apple silicon and Intel

English | [Deutsch](README.de.md) | [Español](README.es.md) | [Français](README.fr.md) | [Türkçe](README.tr.md)

</div>

A small macOS menu bar app for mice of the Logitech MX Master series used with Logi Options+. It makes their buttons
and wheels work the way you want on both of your Macs, including the one you reach through Universal Control.

With Universal Control, one mouse can be used on two Macs. But Logi Options+ settings apply only on the Mac the
mouse is connected to. On the other one, the thumb button and your scroll settings do not work as you set them.
HandleMouse takes the place of Logi Options+ for these settings: it runs on each Mac separately and handles the mouse
input that arrives there. You choose the settings in HandleMouse; it does not read them from Logi Options+.

<img src="assets/settings.png" width="400" alt="The HandleMouse settings window">

## Features

- **Thumb button:** hold it and move the mouse left, right, up or down, or just click it. Each can have its own
  action. By default, this switches between spaces and opens Mission Control and App Exposé.
- **Forward, back and wheel buttons:** an action for each.
- **Actions:** spaces, Mission Control, App Exposé, show desktop, Smart Zoom, back and forward, middle click, media
  and volume keys, screenshot, or any keyboard shortcut you record.
- **Scroll wheel:** direction, speed, smooth scrolling, and ratchet or free spin.
- **Thumb wheel:** direction and speed.
- In English, French, German, Spanish and Turkish.

Your trackpad and other mice are left alone.

## Requirements

- macOS 13 or later, on Apple silicon or Intel
- A Logitech MX Master series mouse connected over Bluetooth. USB receivers are not supported.

## Install

1. Download `HandleMouse.zip` from [Releases](https://github.com/kadirkorkmazz/handlemouse/releases), open it, and
   move HandleMouse to the Applications folder.
2. Open HandleMouse. macOS asks whether to open an app downloaded from the internet; click **Open**.
3. Allow HandleMouse in **System Settings > Privacy & Security > Accessibility**. It starts working by itself.
4. Turn off Logi Options+, as described below.

HandleMouse has no Dock icon. Click its mouse icon in the menu bar for **Settings** and **Open at login**.

### Turn off Logi Options+

While Logi Options+ runs, it takes over the thumb button, and HandleMouse cannot see it. Quitting its window is not
enough, because a part of it keeps running in the background. To stop that part, enter this in Terminal:

```
launchctl bootout gui/$(id -u)/com.logi.cp-dev-mgr
```

It comes back when you restart the Mac. If you don't need Logi Options+ for anything else, uninstall it.

If you use another app that changes scrolling, such as LinearMouse, change scrolling in only one of them.

## Permissions and privacy

- **Accessibility** is required. macOS asks for it because HandleMouse receives mouse and keyboard input, changes
  it, and performs actions. It needs the keyboard part because the thumb button reports itself as ⌘Tab.
- **Input Monitoring** may be needed only for choosing ratchet or free spin, which is stored in the mouse itself.
  If it is, the settings window says so.

Input is handled on your Mac. HandleMouse does not record what you type or do, and it has no code that connects to
the internet. It saves your settings, and writes short notes to the macOS system log, such as which action ran or
that the mouse connected.

## Update

Quit HandleMouse, replace the app in the Applications folder, and open it.

## Uninstall

1. Turn off **Open at login** in the HandleMouse menu, then quit the app.
2. Move it from the Applications folder to the Trash.
3. Remove it from the Accessibility list, and from Input Monitoring if it is there.
4. To delete its settings too, enter `defaults delete io.github.kadirkorkmazz.handlemouse` in Terminal.

## Limitations

HandleMouse does not replace the rest of Logi Options+, such as pointer speed (DPI), battery level or firmware updates.

## Build from source

You need Xcode. Version 27.2 was used; others have not been tried.

```
swift test
./build.sh
```

If `swift test` cannot find XCTest, put `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` in front of it.

`build.sh` creates `dist/HandleMouse.app` and `dist/HandleMouse.zip`. It does not install anything.
Without a Developer ID certificate your build is signed ad hoc, and macOS asks for the Accessibility permission again
after each build.

## License

[MIT](LICENSE). Parts are adapted from [LinearMouse](THIRD_PARTY_NOTICES.md), also under the MIT license.

This project is not affiliated with Logitech or Apple.
