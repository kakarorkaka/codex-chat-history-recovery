---
name: codex-chat-history-recovery
description: Restore or diagnose Codex Desktop/CLI chat histories that disappear after switching model_provider, API relay, custom provider, account, or Codex API gateway. Use when users say old Codex chats, /resume sessions, Recent conversations, project chats, or chat records are missing after using an API proxy, provider switcher, or custom provider. Runs codex-provider-sync safely with status first, backup-aware sync/switch/restore guidance, and encrypted_content caveats.
---

# Codex Chat History Recovery

## Overview

Use this skill to make historical Codex sessions visible again after a provider/account/API relay change. The usual cause is mismatched provider metadata in rollout files, `state_5.sqlite`, and project visibility caches, not deleted chat content.

Prefer the bundled helper script for repeatability:

```bash
bash scripts/recover.sh status
bash scripts/recover.sh sync
```

The script locates Node 24+, reuses or clones `Dailin521/codex-provider-sync`, and runs the upstream CLI against the selected Codex home.

## Workflow

1. Run `bash scripts/recover.sh status` first.
2. Read `Current provider`, rollout provider counts, SQLite provider counts, project visibility, and encrypted content warnings.
3. If the current provider is correct and older chats are marked with another provider, run `bash scripts/recover.sh sync`.
4. If the user explicitly wants to change the root provider, run the upstream `switch <provider-id>` command instead of plain sync.
5. Run `bash scripts/recover.sh status` again and summarize the final alignment.

Default Codex home is `${CODEX_HOME:-$HOME/.codex}`. Pass another home with:

```bash
bash scripts/recover.sh status --codex-home /path/to/.codex
bash scripts/recover.sh sync --codex-home /path/to/.codex
```

## Command Selection

Use `status` for safe inspection. It does not modify Codex files.

Use `sync` when:

- `config.toml` already has the provider the user currently uses.
- rollout files or SQLite still show old providers such as `openai`.
- the user says chats vanished after API relay/provider switch and wants them visible again.

Use upstream `switch` only when the user asks to change provider:

```bash
bash scripts/recover.sh upstream switch custom --codex-home "$HOME/.codex"
```

Use upstream `restore` when the user wants to undo a previous sync:

```bash
bash scripts/recover.sh upstream restore /path/to/backup-dir --codex-home "$HOME/.codex"
```

## Safety Rules

- Always inspect with `status` before writing unless the user has already provided a fresh status output.
- Treat `sync` as metadata repair, not content recovery. It does not edit message text.
- Before write actions, tell the user that upstream `codex-provider-sync` creates a backup under `~/.codex/backups_state/provider-sync/<timestamp>`.
- If sandboxing blocks writes to `~/.codex`, rerun the same command with approval/escalation.
- Do not manually edit rollout files or `state_5.sqlite` when the upstream tool can handle the repair.
- If SQLite is locked, ask the user to close Codex Desktop, Codex CLI, and any app-server using the same Codex home, then retry.
- If rollout files are skipped as locked, report partial success and suggest rerunning sync after the active session ends.

## Interpreting Results

Healthy alignment after sync looks like:

```text
Rollout files:
  sessions: custom: 26
SQLite state:
  sessions: custom: 26
```

If `encrypted_content` warnings remain, explain that the list can be made visible, but continuing or compacting old chats may still fail if the encrypted content belongs to a different provider/account. In that case, use the original provider/account for reliable continuation or start a new session.

Codex Desktop may show only the most recent 50 project chats. If CLI `/resume` can see the chats but Desktop project Recent cannot, mention the upstream 50-item first-page limitation instead of resyncing repeatedly.

## Reporting

When done, report:

- Current provider.
- Rollout and SQLite counts after verification.
- Whether any locked files were skipped.
- Backup path if a write action ran.
- Any encrypted content caveat.
