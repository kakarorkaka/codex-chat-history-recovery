# codex-chat-history-recovery

Codex skill for restoring or diagnosing Codex Desktop/CLI chat histories that disappear after switching `model_provider`, API relay, custom provider, account, or API gateway.

It wraps [Dailin521/codex-provider-sync](https://github.com/Dailin521/codex-provider-sync) with a repeatable status-first workflow and a small helper script.

## Install

Copy this folder into your Codex skills directory:

```bash
cp -R codex-chat-history-recovery "$HOME/.codex/skills/"
```

Then restart Codex or start a new thread.

## Use

Ask Codex:

```text
Use $codex-chat-history-recovery to diagnose and restore Codex chats hidden after switching providers.
```

Or run the bundled helper directly:

```bash
scripts/recover.sh status
scripts/recover.sh sync
```

The helper requires Node.js 24+ because the upstream tool uses `node:sqlite`.

## Safety

- Run `status` before `sync`.
- `sync` repairs metadata only; it does not edit message content.
- The upstream tool creates backups under `~/.codex/backups_state/provider-sync/<timestamp>`.
- Existing `encrypted_content` may still require the original provider/account for reliable continuation or compaction.
