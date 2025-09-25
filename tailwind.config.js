module.exports = {
  content: [
    "./app/views/**/*.{html,erb}",
    "./app/helpers/**/*.rb",
    "./app/javascript/**/*.js",
    './app/components/**/*.rb',
  ],
  theme: {
    extend: {
      safelist: [
        'grid-cols-3'
      ],
      colors: {
        'primary-color': '#6777EF',
      },
      letterSpacing: {
        'extra': '0.15em',
      },
      spacing: {
        '72': '18rem',
      },
      width: {
        '80': '20rem', // 320px
      },
      fontFamily: {
        sans: ["Nunito", "sans-serif"],
      },
      fontSize: {
        'xxs': '0.625rem', // 10px
      },
      keyframes: {
        float: {
          "0%, 100%": { transform: "translateY(0)" },
          "50%": { transform: "translateY(-10px)" },
        },
      },
      animation: {
        float: "float 4s ease-in-out infinite",
        "float-slow": "float 6s ease-in-out infinite",
        "float-delayed": "float 4s ease-in-out infinite 1s",
      },
    },
  },
  plugins: [
    require("@tailwindcss/forms"),
    require("@tailwindcss/typography"),
    require("tw-animate-css"), // optional
  ],
};
