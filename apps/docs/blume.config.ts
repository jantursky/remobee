import { defineConfig } from "blume";

// Fonts come from the @fontsource package, so the build downloads nothing.
const face = (weight: number) => ({
  src: `./node_modules/@fontsource/inter/files/inter-latin-${weight}-normal.woff2`,
  weight,
});

const inter = { name: "Inter", variants: [face(400), face(500), face(600), face(700)] };

export default defineConfig({
  title: "RemoBee",
  description: "A macOS menu bar remote for Samsung Smart TVs, with a Swift package.",
  deployment: { site: "https://remobee-docs.vercel.app" },
  logo: { image: "/logo.svg", text: "RemoBee" },
  github: { owner: "jantursky", repo: "remobee", branch: "main", dir: "apps/docs" },
  footer: { copyright: "MIT License. Not affiliated with or endorsed by Samsung." },
  theme: {
    accent: { light: "#0e95ee", dark: "#27c9f5" },
    background: { light: "#ffffff", dark: "#0f1012" },
    mode: "system",
    fonts: {
      display: inter,
      body: inter,
    },
  },
  ai: { openInChat: false },
  // No analytics, so a rating would go nowhere.
  feedback: false,
});
