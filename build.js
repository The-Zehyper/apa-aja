const fs = require("fs");
const path = require("path");

const url = process.env.SUPABASE_URL;
const key = process.env.SUPABASE_ANON_KEY;

if (!url || !key) {
  console.error("Environment Variables SUPABASE_URL dan SUPABASE_ANON_KEY wajib diisi di Vercel.");
  process.exit(1);
}

const out = path.join(__dirname, "dist");
fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(out, { recursive: true });
fs.copyFileSync(path.join(__dirname, "index.html"), path.join(out, "index.html"));

const config = { url, key };
fs.writeFileSync(
  path.join(out, "config.js"),
  "window.DONWAY_CONFIG = " + JSON.stringify(config) + ";\n",
  "utf8"
);

console.log("Donway Apps siap dibuild ke folder dist.");
