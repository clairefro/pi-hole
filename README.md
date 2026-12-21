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

Setup initializes a separate Git repository in `workspace/` if it does not
already contain one, using Git in the container. Docker must be running. Setup
also copies `workspace.gitignore` to `workspace/.gitignore` if absent. For a new
repository, its initial commit contains only `.gitignore`; existing repositories
are not committed.

Container commits default to `Pi Agent <pi-agent@localhost>`. To change the
identity, add these lines to `.env` with your preferred name and email. Configure
them before running setup if you want to use them for the initial commit:

```dotenv
GIT_AUTHOR_NAME=Your Name
GIT_AUTHOR_EMAIL=you@example.com
```

The committer defaults to the author; set `GIT_COMMITTER_NAME` and
`GIT_COMMITTER_EMAIL` separately to change it. These environment variables
override Git's configured identity inside the container. Existing `.env` files
are not changed by setup.

To review future edits with `git diff`, first stage and commit the files you
want to track. For example, inside Pi:

```text
!!git add -- challenge.js
!!git commit -m "Track workspace files"
```

In Pi, use `!git diff` to review changes to tracked files.

## Usage

```sh
./run                                       # launch Pi

./run 'ls -la /workspace'                   # run one-off command

docker compose run --rm --entrypoint sh pi  # shell

```

Exit Pi with `Ctrl+C` or `Ctrl+D`. Inspect a live container in another tab via `docker ps` + `docker exec -it <name> sh`.

## Host vs. Container

| Host               | Container                                          |
| ------------------ | -------------------------------------------------- |
| `workspace/`       | `/workspace` — files you work on                   |
| `pi-state/` volume | `/pi-state/home` — Pi settings and session history |
| `.env`             | API endpoint, model, and key configuration         |

The container starts in `/workspace` with `HOME=/pi-state/home`. After changing `.env` or models, rerun `./run` (Docker Compose rebuilds the image). Reset Pi state with `docker compose down -v`; remove a stuck container with `docker rm -f pi-dev`. Keep API keys out of Git; `.env` is ignored.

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
