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

The frontend uses Vitest, so use `bun run test` to invoke the `package.json`
script. `bun test` invokes Bun's built-in test runner instead and is not the
test command for this project.
