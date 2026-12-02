# University Attendance Tracker

The application is split into a React frontend in `client/` and a Gleam
backend in `server/`.

## Tests

Run each test suite from its project directory:

```sh
cd client
bun run test

cd ../server
gleam test
```

> **NOTE:** The frontend uses Vitest, so use `bun run test` to invoke the `package.json`
script. `bun test` invokes Bun's built-in test runner instead and is not the
test command for this project.

## Local development

Install Gleam and Erlang/OTP via Pacstall on Rhino Linux:

```sh
pacstall -I gleam-bin
```

Ensure Bun is installed on the system:

```sh
curl -fsSL https://bun.sh/install | bash
```

Start the frontend from the `client` directory:

```bash
cd client
bun install
bun --bun run dev
```

- When Pacstall prompts to install Erlang as an optional dependency, say yes.
- Also install Podman with a Compose provider (`podman-compose`). The local PostgreSQL service uses Podman's networking tools. On Rhino Linux (Ubuntu-based), install the missing tools if Podman reports `nft: No such file or directory` or `aardvark-dns binary not found`:

```sh
sudo apt install nftables aardvark-dns
```

Start PostgreSQL and then the Gleam server:

```sh
cd server
podman compose up -d
set -a
. ./.env
set +a
gleam run
```

Gleam does not load `.env` automatically. Copy `.env.example` to `.env` and
configure its values before running these commands.

The server listens on <http://localhost:8000>.

### API testing with Bruno

Open the `bruno/` folder as a collection in Bruno. Its **Local** environment is
selected by default and points to `http://localhost:8000`. 

Run tests with `gleam test`. To stop PostgreSQL, run `podman compose down`;
this leaves the database volume intact.

To generate type safe SQL run: `DATABASE_URL=postgres://gleam:gleam@localhost:5432/gleamdb gleam run -m squirrel`