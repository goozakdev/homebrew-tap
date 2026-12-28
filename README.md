# Obelo Homebrew Tap

Homebrew formula for [Obelo](https://github.com/goozakdev/obelo-server), a
self-hosted media server for movies, TV, and music (macOS Apple Silicon).

## Install

```sh
brew tap goozakdev/tap
brew install obelo
```

Or in one command:

```sh
brew install goozakdev/tap/obelo
```

## Run as a background service

```sh
brew services start obelo
```

Obelo listens on <http://localhost:8080> by default.

- Configuration: `$(brew --prefix)/etc/obelo/obelo.env`
- Data directory: `$(brew --prefix)/var/obelo`
- Logs: `$(brew --prefix)/var/log/obelo.log`

After editing `obelo.env`, restart the service:

```sh
brew services restart obelo
```

## Upgrade

```sh
brew update
brew upgrade obelo
brew services restart obelo
```
