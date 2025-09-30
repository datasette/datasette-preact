dev *options:
      uv run \
      --with-editable '.' \
      datasette \
        --template-dir=./examples/templates \
        --static mnt:./examples/static \
        --plugins-dir=./examples \
        --memory \
        {{options}}

dev-watch *options:
  DATASETTE_SECRET=abc123 \
  watchexec \
    --stop-signal SIGKILL \
    --ignore '*.db' \
    --ignore '*.db-journal' \
    --ignore '*.db-wal' \
    --restart \
    --clear -- \
      just dev {{options}}

preact_version := `jq -r '.version' node_modules/preact/package.json`
htm_version := `jq -r '.version' node_modules/htm/package.json`
preact_outfile := "preact-" + preact_version + "-htm-" + htm_version + ".min.js"

js:
  rm datasette_preact/static/*.js
  echo 'export * from "htm/preact/standalone";'  \
    | just js-build --outfile=datasette_preact/static/{{preact_outfile}}

js-build *options:
   ./node_modules/.bin/esbuild --format=esm --minify --bundle {{options}}