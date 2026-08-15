/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    "./src/app/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/components/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/lib/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        ink: {
          50: "#f3f7f5",
          100: "#e2ebe6",
          200: "#c5d6cc",
          300: "#9bb5a7",
          400: "#6f917f",
          500: "#517564",
          600: "#3e5c4e",
          700: "#334a40",
          800: "#2b3d35",
          900: "#24332d",
          950: "#121c18",
        },
        moss: {
          300: "#7dcaa0",
          400: "#4eb882",
          500: "#2f9a66",
          600: "#227b50",
        },
        sand: {
          400: "#d2b56a",
          500: "#c4a35a",
        },
      },
      fontFamily: {
        sans: ["var(--font-outfit)", "Segoe UI", "sans-serif"],
        mono: ["var(--font-jetbrains)", "ui-monospace", "monospace"],
      },
      boxShadow: {
        panel: "0 24px 60px rgba(0, 0, 0, 0.28)",
      },
      backgroundImage: {
        mesh:
          "radial-gradient(1200px 600px at 8% -10%, rgba(47, 154, 102, 0.22), transparent 55%), radial-gradient(900px 500px at 100% 0%, rgba(196, 163, 90, 0.12), transparent 50%), linear-gradient(165deg, #0c1210, #14201b 45%, #0e1713)",
      },
      keyframes: {
        rise: {
          "0%": { opacity: "0", transform: "translateY(12px)" },
          "100%": { opacity: "1", transform: "translateY(0)" },
        },
        pulseSoft: {
          "0%, 100%": { opacity: "0.45" },
          "50%": { opacity: "1" },
        },
      },
      animation: {
        rise: "rise 700ms ease-out both",
        "pulse-soft": "pulseSoft 1s ease-in-out infinite",
      },
    },
  },
  plugins: [],
};
