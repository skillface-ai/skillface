# Skillface

A macOS app that turns a skill into an app.

A skill is a good set of instructions with nowhere to live: every run starts from an empty
context, prints its state as text, and asks you to paste it back next time. Skillface gives a skill
an interface of its own, a memory that outlives every session, and sessions you can come back to.
The skill keeps doing the thinking.

Take [Socratic Tutor](https://github.com/janestreet/agent_skills/blob/master/socratic-tutor/SKILL.md).
As a skill it draws its skill map in ASCII and has a "save state" command. As a Skillface app the map
is on screen, kept in memory, and tomorrow's session starts from where today's stopped.

## The flow

1. **Drop a skill** on home, paste one or a link to one, or pick an installed skill from the selected agent.
   A link to a GitHub repository, or a dropped folder of skills, makes one app from all of them.
2. **Read.** The builder reads the skill and asks what only you can answer, one question at a
   time, with the likely answers as buttons. Given a repository, it first reads all of it and
   works out the workflow its skills make: which starts, what each hands to the next.
3. **Draw.** It works out what kind of tool the skill is (a study tool, a review desk, a planner,
   a console…) and draws three versions for that job, at once. You see them live, side by side, on sample
   data, and take one.
4. **Shape.** Say what to change in the one you chose until it's right, then ship it.
5. **Ship.** It writes what the running app needs (which memory to keep, and how) and checks
   its work. The app opens on its first session.
6. **Rehearse**, for a skill that runs things. Nothing in a build is run, so the app tries itself
   out first: it asks to run commands, goes through the whole workflow once on a small example,
   installs and fixes what that turns up, and keeps what it learned in memory as `setup.md`.

Home is that drop target with a dock of the apps you used last; **All apps** (⌘K) is the dock
risen into a sheet, with the box to find one already taking the keyboard. An open app fills the
window: its sessions run along the top as one lifeline, **What it knows** opens its memory beside
it as files you can read and put right, and **Reshape** goes back to the builder, in the session
the app was built in, so it knows what's there and why.

## How it works

An app is a folder in `~/Library/Application Support/Skillface/Apps/`:

| File | What it is |
|---|---|
| `SKILL.md` | The skill, as it was added, in an app made from one |
| `source/` | The repository, as it came, in an app made from several. Read-only |
| `APP.md` | What the builder adds for the running agent: which memory to keep, and how |
| `app.json` | Name, symbol, and how far the build is |
| `interface.html` | What you see: one self-contained page |
| `demo.json` | Sample memory and messages, for the design's preview |
| `designs/` | The versions the builder drew to choose from |
| `memory/` | What outlives every session |
| `work/` | Where its commands run and what they make, if you let it run any |
| `sessions/` | Every conversation, one JSON file each |

Choose **Claude Code**, **Codex**, **Antigravity** or **Grok** from the **Agent** picker on Home or in an open app’s **•••** menu.
Skillface looks for each (`claude`, `codex`, `agy`, `grok`) at launch and offers the ones this Mac has; if the one you chose is gone, it
uses the first it found. The choice is saved for all apps and takes effect on the next message, including in the builder.
Install and sign in to the selected CLI in Terminal first. Codex requires a CLI with named
permission profiles and `exec --ignore-user-config` support (developed with 0.171.0).

Claude Code resumes its native session. Codex receives Skillface’s saved conversation and current
app files each turn. Switching back to Claude includes the exchange it missed. The builder
uses the same six skills with either CLI. Without terminal access, Codex returns its reply
and proposed file changes together. Skillface saves builder files or session memory as appropriate.
Antigravity and Grok always work that way, with every tool denied: neither has a sandbox Skillface
can hold to PyPI and an app’s folders, so an app run by one never runs commands, even with
**Use the Terminal** on. Antigravity keeps its web search, which it has no rule to deny.

A skill that runs scripts needs a shell. An app gets one only when you turn on **Use the
Terminal** in its ••• menu, and then inside the selected agent’s sandbox: no network but PyPI, for the Python packages a skill needs, and it can write
only in its `memory/` and `work/`. It can read most other files on your Mac. Python packages it
installs itself, into `work/`; anything else a script needs (Homebrew, LaTeX), it shows you
the command and runs it on your Mac once you approve it.

The interface is a web page that is handed `window.skillface` (the messages, the memory, `send`) and
nothing else. It loads nothing from the network and can't navigate.

## Commands

```sh
make run      # open Skillface
make check    # build + test
make shots    # .build/shots/*.png, every screen on sample data
make app      # .build/app/Skillface.app
make dist     # .build/dist/Skillface-<version>.dmg, its sha256, and the same dmg as Skillface.dmg
```

`make dist` has Finder lay out the installer window, so its first run asks to let your terminal
control Finder.

Every push and pull request runs `make check` and `make dist` on GitHub. To release, set the version in
`App/Info.plist`, commit, and push the tag `v<version>`: the dmg is published as a GitHub release.
It is also there as `Skillface.dmg`, so
`https://github.com/skillface-ai/skillface/releases/latest/download/Skillface.dmg` is always the latest.

A release opens without a Gatekeeper warning only when it is signed with a Developer ID and notarized
by Apple, which the release does once the repository has these secrets (it is ad-hoc signed without them):

| Secret | What it is |
|---|---|
| `MACOS_CERT_P12` | The Developer ID Application certificate and its key, exported as .p12, base64 |
| `MACOS_CERT_PASSWORD` | The password that .p12 was exported with |
| `NOTARY_KEY_P8` | An App Store Connect API key (.p8), base64 |
| `NOTARY_KEY_ID` | That key's ID |
| `NOTARY_ISSUER` | The issuer ID shown above the keys in App Store Connect |

`$SKILLFACE_HOME` moves everything Skillface keeps. The live test builds a real app with your Claude Code:
`SKILLFACE_LIVE=/tmp/skillface SKILLFACE_SKILL=path/to/SKILL.md swift test --filter Live`. With
`SKILLFACE_REPO=<link>` it fetches a real repository instead, which asks nothing of Claude Code.
