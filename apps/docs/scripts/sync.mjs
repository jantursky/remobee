// Copies what the docs share with the repository, so the two cannot drift.
import { copyFileSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";

const root = new URL("../../../", import.meta.url);
const docs = new URL("../", import.meta.url);

mkdirSync(new URL("public/", docs), { recursive: true });
for (const name of ["logo.svg", "icon.svg"]) copyFileSync(new URL("design/icon.svg", root), new URL(`public/${name}`, docs));

const changelog = readFileSync(new URL("CHANGELOG.md", root), "utf8").replace(/^# Changelog\n/, "");
writeFileSync(new URL("docs/changelog.mdx", docs), `---\ntitle: Changelog\ndescription: What changed in each version.\n---\n${changelog}`);
