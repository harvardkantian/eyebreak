# EyeBreak

A tiny macOS background app that reminds you to follow the **20/20/20 rule**: every 20 minutes, look at something 20 feet (6 m) away for 20 seconds.

It has no Dock icon and no menu bar item. It starts at login, counts the time you're actively using your Mac, and sends a notification after 20 minutes of continuous use.

## How it works

- Active time is measured from keyboard/mouse input.
- 60 seconds without input counts as a break and resets the timer.
- Sleep, screen sleep, and screen lock also reset the timer.
- Notifications use `UserNotifications`. If macOS doesn't authorize the app (it's only ad-hoc signed), it falls back to `osascript` notifications, which show the Script Editor icon.

## Requirements

- macOS (built and tested on macOS 27 / Apple Silicon)
- Swift toolchain (`swiftc`) from Xcode or the Command Line Tools

## Install

```sh
./build.sh      # builds and ad-hoc signs build/EyeBreak.app
./install.sh    # copies it to ~/Applications and registers a login LaunchAgent
```

macOS may show a "background activity" banner the first time. You can manage it in System Settings > General > Login Items & Extensions.

## Uninstall

```sh
./uninstall.sh
```

## Configuration

Edit the constants at the top of `src/main.swift`, then rebuild and reinstall:

| Setting | Default | Meaning |
|---|---|---|
| `workInterval` | 20 min | Active time before a reminder |
| `breakIdle` | 60 s | Inactivity that counts as a break |
| `pollEvery` | 5 s | How often activity is checked |

`workInterval` can also be overridden for testing: `EYEBREAK_SECONDS=12 build/EyeBreak.app/Contents/MacOS/EyeBreak`. Pass `--test` to fire one notification immediately.

## Credits

Built with [Claude](https://www.anthropic.com/claude) (Anthropic), credited as a co-author.

## License

MIT
