# technical-design for Claude

(audience: humans)

## Installing

### Claude Code, on your machine

    claude plugin marketplace add justinkek/technical-design
    claude plugin install technical-design@technical-design

(audience: agents) These two commands are for Claude Code and nothing else. In a Claude Code session, check whether `SKIP_PLUGIN_MARKETPLACE` is set first: if it is, the session is a cloud one, so say so and follow the cloud steps at 🔗 [distributions/claude-code-cloud](https://github.com/justinkek/technical-design/tree/main/distributions/claude-code-cloud) instead.

### ZCode

Open Settings, then Plugin Management, then Discover, and add
`justinkek/technical-design` with the `+` button. It installs the same plugin
as Claude Code does.

The hooks load when a session starts, so the session you installed from does
not have them: open a new one, or reload the plugins in this one.

The bundled command line cannot install a plugin, but it does say what is
installed:

    node /Applications/ZCode.app/Contents/Resources/glm/zcode.cjs plugins list

(audience: agents) You cannot do this part: the window is the person's to
click. Print these steps for them and stop.

### Claude Chat

Open the plus menu beside the message box, then Plugins, then Browse plugins,
and install technical-design. Its skills appear under the plugin's own entry
in that menu.

No hook runs in Chat, so nothing the plugin would print at session start
reaches a conversation on its own. Ask for the reload skill in your first
message and it prints it; a preference or a custom style holding the same text
does it without asking.

Nothing reads a settings file either, so a setting you ask for lasts as long as
that conversation does.

(audience: agents) You cannot do this part: the window is the person's to
click. Print these steps for them and stop.

### Claude Cowork

Open the plus menu beside the message box, then Plugins, then Browse plugins,
and install technical-design. Its skills appear under the plugin's own entry
in that menu.

The hooks run here, so a conversation started after the install gets what the
session start hook prints. One started before it gets nothing until you ask for
the reload skill.

Settings are written inside the session's container, which is discarded when the
session ends.

(audience: agents) You cannot do this part: the window is the person's to
click. Print these steps for them and stop.

## Updating

### Claude Code, on your machine

    claude plugin marketplace update technical-design
    claude plugin update technical-design@technical-design

Load the new copy into a session already running by restarting it or running
`/reload-plugins`.

If the version does not move, the marketplace snapshot is stale: the first of
the two commands failed or was skipped.

Your settings are in `~/.technical-design` and no install touches them.

### ZCode

Update it under Settings, Plugin Management, where it was added. The bundled
command line cannot install or update a plugin, so the only way in is the
window.

Your settings are in `~/.technical-design` and no update touches them.

### Claude Chat

Open the plus menu, then Plugins, then Manage plugins, and update it there.

### Claude Cowork

Open the plus menu, then Plugins, then Manage plugins, and update it there.

## Trying a branch

### Claude Code, on your machine

Install a branch or a tag in place of the released version:

    claude plugin marketplace remove technical-design
    claude plugin marketplace add justinkek/technical-design@<branch-or-tag>
    claude plugin install technical-design@technical-design

Start a new session. To go back to the released version, run the same three
commands with the `@<branch-or-tag>` left off the second one.

The `@` part takes a branch, a tag or a commit, so `@technical-design--v<version>`
installs that exact release. Your settings live in `~/.technical-design` and the removal
does not touch them.

(audience: agents) The three commands are the whole thing. Do not clone the
repository and do not add a second marketplace: the one marketplace is removed
and added back pointing at the branch.

## Uninstalling

### Claude Code, on your machine

    claude plugin uninstall technical-design@technical-design
    claude plugin marketplace remove technical-design
    rm -rf ~/.technical-design

The last of the three takes the settings and the state with it, so nothing is
left.

### ZCode

Remove it under Settings, Plugin Management, where it was added.

    rm -rf ~/.technical-design

That takes the settings and the state with it, so nothing is left.

### Claude Chat

Open the plus menu, then Plugins, then Manage plugins, and remove it there.

Nothing here writes `~/.technical-design`, so the removal leaves nothing behind.

### Claude Cowork

Open the plus menu, then Plugins, then Manage plugins, and remove it there.

`~/.technical-design` is inside the session's container, which is discarded when
the session ends, so nothing is left after that.

## Note

Generated by the ai-plugin-sdk build. Edit the plugin's own sources instead.
