# pi-hole

Isolated Docker sandbox for `pi` with a custom OpenAI-compatible endpoint and host file export.

see [Pi documentation](https://docs.pi.dev/latest)

Requirements

- Docker
- OpenAI compatible LLM endpoint

## First Use

```sh
chmod +x run setup
./setup
./run
```

## Usage

```sh
./run                                       # launch Pi

./run 'ls -la /workspace'                   # run one-off command

docker compose run --rm --entrypoint sh pi  # shell

```

Exit Pi with `Ctrl+C` or `Ctrl+D`. Inspect a live container in another tab via `docker ps` + `docker exec -it <name> sh`.

## Host vs. Container

| Host | Container |
| --- | --- |
| `workspace/` | `/workspace` — files you work on |
| `pi-state` Docker volume | `/pi-state/home` — Pi settings and session history |
| `.env` | API endpoint, model, and key configuration |

The container starts in `/workspace` with `HOME=/pi-state/home`. Rerun `./run` after changing `.env`; Docker Compose rebuilds the image and restores the model configuration. Reset Pi state with `docker compose down -v`; remove a stuck container with `docker rm -f pi-dev`. Keep API keys out of Git; `.env` is ignored.

## Pi Usage

### Prompting & Files

- **Send:** `Enter` (`Shift+Enter` for newline, `Ctrl+G` for external editor)
- **Reference files:** `@` to search, `Tab` to autocomplete
- **Images:** paste or drag into terminal
- **Toggle views:** `Ctrl+O` tool outputs, `Ctrl+T` thinking blocks

### Running Bash Commands

Prefix a command with `!` to run it and send its output to Pi, or use `!!` to run it without sending the output to Pi.

```text
!pwd
!ls -la
!!git status --short
```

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
