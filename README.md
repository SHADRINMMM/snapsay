# Snapsay

Screenshot it. Say what's wrong. It lands in Claude Code.

Snapsay is a Mac menu bar app. Select an area of the screen, type or dictate a comment, press Return.
The capture and your comment go to the Claude Code session you typed in last. No files to save,
no paths to paste.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/SHADRINMMM/snapsay/main/install.sh | sh
```

macOS 13 or later, Apple silicon or Intel (Intel builds are new and less tested). Free.

The script puts `Snapsay.app` in `~/Applications` and adds the Snapsay hook to `~/.claude/settings.json`.
It keeps your old settings file as `settings.json.before-snapsay`. No sudo, nothing outside your home
folder. [Read it first](install.sh), it is short.

Run the same command again to update. Uninstall:

```sh
curl -fsSL https://raw.githubusercontent.com/SHADRINMMM/snapsay/main/install.sh | sh -s -- --uninstall
```

Snapsay is not notarized by Apple yet. A file downloaded with `curl` opens without the
"unidentified developer" dialog. A downloaded `Snapsay.zip` from Releases works too, but macOS will
ask you to allow it in System Settings → Privacy & Security. After each update macOS asks for Screen
Recording permission again.

## Use

1. Press **⌥⇧⌘4** (Option-Shift-Command-4) and select an area.
2. A small window shows the capture. Type a comment, or dictate it with any dictation app.
3. Pick where it goes:
   - **↩** sends it to the Claude Code session you typed in last;
   - **⌘2** sends it to the session before that;
   - **⌘3–⌘6** are places you pin in Settings: an app, an issue tracker, an SSH host;
   - **⌘K** lists every place;
   - **⌘S** just saves it.

The agent gets the image path and your comment with your next message. If it is busy, the capture
arrives at its next tool call. Each capture arrives once, in one session only.

The capture is also in the clipboard. Rich text editors such as TextEdit paste the image with the
comment under it. In Claude Code, paste the image with **⌃V** (Control-V).

## More

- **Reviews.** Capture several areas in a row, one comment each. The whole set goes to the agent
  as one block, and you get one HTML page to share with people.
- **Archive.** Each capture is a PNG and a JSON file in `~/Pictures/Snapsay`. The agent can search
  it: `Snapsay --list --grep WORD`.
- **Remote agents.** Send a capture over SSH to a machine where your agent runs. The PNG and JSON go
  to `~/snapsay` there, and the comment with the remote path goes to your clipboard: paste it into
  that session. Snapsay uses the system `ssh` with key login only.
- **Screen text.** **⌥⇧⌘T** reads the text in an area on your Mac (English and Russian).
- **Terminal tables.** A table copied from a terminal pastes into Notes, Docs or Mail as a real
  table, and is saved as CSV.

## Claude Code

The installer adds two hook entries to `~/.claude/settings.json`:

```json
{
  "hooks": {
    "UserPromptSubmit": [
      { "hooks": [ { "type": "command", "timeout": 5,
        "command": "\"$HOME/Applications/Snapsay.app/Contents/MacOS/Snapsay\" --hook || true" } ] }
    ],
    "PostToolUse": [
      { "hooks": [ { "type": "command", "timeout": 5,
        "command": "\"$HOME/Applications/Snapsay.app/Contents/MacOS/Snapsay\" --hook || true" } ] }
    ]
  }
}
```

`|| true` keeps your messages going even if the app is moved or deleted. The PostToolUse entry
delivers a capture to a busy session at its next tool call. It takes about 20 ms per call and
prints nothing when there is no capture.

To add or remove the hook yourself:

```sh
~/Applications/Snapsay.app/Contents/MacOS/Snapsay --install-hook
~/Applications/Snapsay.app/Contents/MacOS/Snapsay --uninstall-hook
```

A session shows up in Snapsay after you send a message in it.

### As a Claude Code plugin

The hook also ships as a plugin. The plugin is only the hook: install the app first.

```
/plugin install snapsay --marketplace SHADRINMMM/snapsay
```

On older Claude Code: `/plugin marketplace add SHADRINMMM/snapsay`, then `/plugin install snapsay@snapsay`.
If the installer already added the hook to your settings, the plugin's copy stays quiet, so each capture
is delivered once (Snapsay 0.7.1 or later).

## Privacy

Captures, comments and the archive stay on your Mac. Snapsay makes no network requests of its own.
It connects only when you pick an SSH host (with the system `ssh`), or when you open an issue
tracker link (in your browser).

Permissions: Screen Recording, to capture the area you select. No Accessibility permission is
needed: the shortcut uses the system hotkey API.

## Feedback

Open an issue in this repository.

## License

Free to use. The source code is not public. See [LICENSE](LICENSE).
