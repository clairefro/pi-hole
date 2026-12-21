# pi-hole

Isolated Docker sandbox for `pi` with a custom OpenAI-compatible endpoint and host file export.

see [Pi documentation](https://docs.pi.dev/latest)

## First Use

```sh
chmod +x run setup
./setup # creates .env from .env.example the first time
# Edit .env with your endpoint URL, model ID, and API key.
./setup # generates models.json from .env (use --force to regenerate an existing file)
./run
```

## Usage

```sh
./run                                       # launch Pi
./run 'ls -la /workspace'                   # run one-off command
docker compose run --rm --entrypoint sh pi  # shell
./pull-out <path> [dest]                    # export to dest on host machine (skips deps/build dirs)
```

Exit Pi with `Ctrl+C` or `Ctrl+D`. Inspect a live container in another tab via `docker ps` + `docker exec -it <name> sh`.

## Layout & Gotchas

- `compose.yaml` + `models.json` → mounts `pi-workspace` (`/workspace`) and `pi-state` (`/pi-state`, `HOME=/pi-state/home`).
- `pull-out` (`chmod +x pull-out`) → read-only volume export script in this folder.
- `user: "0:0"` + `cap_drop: [ALL]` avoids Docker Desktop `chown`/`EACCES` errors.
- Reset state: `docker compose down -v` | Clear stuck name: `docker rm -f pi-dev`.
- Keep literal test keys out of Git; store your key in `.env`, which is ignored by Git.

## Pi Usage

### Prompting & Files

- **Send:** `Enter` (`Shift+Enter` for newline, `Ctrl+G` for external editor)
- **Reference files:** `@` to search, `Tab` to autocomplete
- **Images:** paste or drag into terminal
- **Shell commands:** `!<cmd>` (sends output to Pi), `!!<cmd>` (does not send output)
- **Toggle views:** `Ctrl+O` tool outputs, `Ctrl+T` thinking blocks

### Controlling Mid-Task

- **Steer next step:** type + `Enter`
- **Queue follow-up:** type + `Alt+Enter` (`Alt+Up` to pull back)
- **Stop:** `Escape`

### Slash Commands

- `/model` (`Ctrl+L`) — switch models
- `/thinking` (`Shift+Tab`) — cycle reasoning level
- `/new` / `/resume` / `/name` — manage sessions
- `/compact` — trim conversation history
- `/session` — token usage, cost, session ID
- `/tree`, `/fork`, `/clone` — branch session
- `/copy` (`Ctrl+X`) — copy last response
- `/export` — save session (HTML/JSONL)

### Resuming Sessions

- `pi -c` / `pi --continue` — most recent session in `/workspace`
- `pi -r` / `pi --resume` — pick from saved sessions
- `pi --no-session` — throwaway session
