# GitLab CI/CD pipeline for a C application

[Русская версия](README.ru.md)

A GitLab CI/CD pipeline that builds a small C application, enforces `clang-format`, runs integration tests, stores artifacts, deploys manually over SSH and sends Telegram notifications.

The C sample application and Makefile are School 21 starter material; the pipeline and deployment scripts are the implementation here. See [NOTICE](NOTICE).

## Overview

The pipeline has four stages:

| Stage | What it does | Gate |
|---|---|---|
| `build` | `make clean` and `make` in `code-samples`; stores `DO` for 30 days | Compilation |
| `style` | `clang-format -n --verbose --Werror` | Code style |
| `test` | `src/integration_test.sh` | 8 integration checks |
| `deploy` | Manual `scp` to the deployment VM, `chmod`, run `DO 6` | Manual approval |

All jobs send a Telegram notification on failure; `test` and `deploy` also send one on success.

## Stack

| Layer | Components |
|---|---|
| CI/CD | GitLab CI, gitlab-runner |
| Build | gcc, make |
| Style | clang-format |
| Tests | Bash integration tests |
| Deployment | scp, ssh |
| Notifications | Telegram Bot API, curl |

## Results

- Build stage compiles the C application.
- Style stage fails the pipeline on formatting errors.
- Integration tests pass 8 of 8 checks locally.
- Artifact `code-samples/DO` is kept for 30 days.
- Deploy stage is manual and runs the deployed binary on the deployment VM.
- Telegram notifications cover failures in all jobs and success in `test` and `deploy`.

## Repository layout

```text
.
├── .gitlab-ci.yml
├── LICENSE
├── NOTICE
├── code-samples
│   ├── .clang-format
│   ├── .gitkeep
│   ├── main.c
│   └── Makefile
└── src
    ├── deploy.sh
    ├── integration_test.sh
    └── notification_telegram.sh
```

`code-samples/DO` is a generated binary and is ignored by Git.

## Quick start

### Prerequisites

- A GitLab project with CI/CD enabled.
- A GitLab runner registered with tag `DO6`.
- gcc, make and clang-format on the runner.
- SSH access from the runner to the deployment VM.
- A Telegram bot and chat id.
- A Telegram proxy if the runner cannot reach Telegram directly.

### Configure

Runner variables:

- `TELEGRAM_BOT_TOKEN` — bot token;
- `TELEGRAM_USER_ID` — chat id;
- `TELEGRAM_PROXY` — proxy URL; the script defaults to the lab proxy `socks5h://10.0.2.2:10808`, and an empty value does not disable it.

The notification script reads `/home/gitlab-runner/.telegram_env` if present. The deploy script defaults to the lab address `elinorco@10.10.0.2:/usr/local/bin/DO`; `DEPLOY_TARGET` and `DEPLOY_DEST` are portfolio additions and can override it.

### Run the pipeline

```bash
git push <remote> <branch>
```

The pipeline runs `build`, `style` and `test`. The deploy job waits for manual approval.

### Deploy manually

Start the `deploy` job in GitLab. It copies `code-samples/DO` to the deployment VM, makes it executable and runs `DO 6`. The output is not asserted.

### Verify locally

```bash
make -C code-samples clean
make -C code-samples
bash src/integration_test.sh
clang-format -n --verbose --Werror code-samples/*.c
```

## What was implemented

- Four-stage GitLab pipeline with `needs` dependencies.
- Build artifacts with 30-day retention.
- Mandatory `clang-format` gate.
- Eight integration checks, including error cases.
- Manual SSH deployment and remote run.
- Telegram notifications for failures in all jobs and success in `test` and `deploy`.
- Configurable deploy target.

## Problems and solutions

| Problem | Cause | Fix |
|---|---|---|
| YAML did not parse unquoted `after_script` commands | `:` and spaces in inline shell commands | Wrapped the commands in quotes |
| Failure notifications could not read Telegram variables | `after_script` runs in a separate shell | Source `.telegram_env` inside `notification_telegram.sh` |
| Failure notification path was untested | Success path worked, failure path did not | Temporarily broke the expected output to exercise the failure path, then reverted |

## Limitations

- The pipeline expects a runner tagged `DO6`.
- The default deploy target is the lab address; override it for another host.
- The Telegram proxy default is lab-specific; set `TELEGRAM_PROXY` for your network. An empty value does not disable the proxy.
- The C application is a School 21 sample, not production code.
- `clang-format` was not available locally; the style stage is verified by configuration only.
- This is a lab pipeline, not a production deployment.

## Documentation

Pipeline definition: [`.gitlab-ci.yml`](.gitlab-ci.yml). Deployment and notification helpers: `src/`.

## License

MIT for the CI/CD configuration and scripts. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
