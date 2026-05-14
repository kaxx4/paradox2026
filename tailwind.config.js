/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{ts,tsx,js,jsx}'],
  theme: {
    extend: {
      colors: {
        // New palette (primary tokens)
        bg:   '#FBF5E6',  // cream paper
        ink:  '#181818',  // near-black
        c1:   '#FF4338',  // red
        c2:   '#FFD23F',  // yellow
        c3:   '#B79CED',  // purple
        c4:   '#B79CED',  // aliased to c3 — orange removed  // orange
        // Aliases kept for backward compat with older page code
        hot:  '#FF4338',  // → c1
        acid: '#FFD23F',  // → c2
        cool: '#B79CED',  // → c3
      },
      fontFamily: {
        // Stretchy pairing (from handoff theme.jsx)
        display: ['Boldonse', '"Bricolage Grotesque"', 'sans-serif'],
        body:    ['"Bricolage Grotesque"', 'system-ui', 'sans-serif'],
        mono:    ['"JetBrains Mono"', '"Courier New"', 'monospace'],
        hand:    ['Caveat', 'cursive'],
      },
      letterSpacing: {
        tightest: '-0.04em',
        tight:    '-0.02em',
      },
      borderWidth: {
        '1.5': '1.5px',
      },
      keyframes: {
        // Page transitions
        slideUp: { '0%': { transform: 'translateY(40px)', opacity: '0' }, '100%': { transform: 'translateY(0)', opacity: '1' } },
        fadeIn:  { '0%': { opacity: '0' }, '100%': { opacity: '1' } },
        // Marquee scroll
        marquee: { '0%': { transform: 'translateX(0)' }, '100%': { transform: 'translateX(-50%)' } },
        // Floating mascots / stickers
        bob: {
          '0%, 100%': { transform: 'translateY(0px) rotate(-2deg)' },
          '50%':       { transform: 'translateY(-12px) rotate(2deg)' },
        },
        bobR: {
          '0%, 100%': { transform: 'translateY(0px) rotate(2deg)' },
          '50%':       { transform: 'translateY(-10px) rotate(-1deg)' },
        },
        ssFloat: {
          'from': { transform: 'translateY(0) rotate(var(--r, 0deg))' },
          'to':   { transform: 'translateY(-8px) rotate(calc(var(--r, 0deg) + 2deg))' },
        },
        // Dot pulse
        pulse: {
          '0%':   { transform: 'scale(1)', opacity: '0.5' },
          '100%': { transform: 'scale(2.4)', opacity: '0' },
        },
        // Countdown flip
        flipUp: {
          '0%':   { transform: 'translateY(-100%)', opacity: '0' },
          '100%': { transform: 'translateY(0)', opacity: '1' },
        },
        // Old keyframes kept
        pop:       { '0%': { transform: 'rotate(-6deg) scale(0.4)', opacity: '0' }, '60%': { transform: 'rotate(-6deg) scale(1.15)', opacity: '1' }, '100%': { transform: 'rotate(-6deg) scale(1)', opacity: '1' } },
        wiggle:    { '0%, 100%': { transform: 'rotate(-1deg)' }, '50%': { transform: 'rotate(1deg)' } },
        floatY:    { '0%, 100%': { transform: 'translateY(0)' }, '50%': { transform: 'translateY(-6px)' } },
        pulseRing: { '0%': { boxShadow: '0 0 0 0 rgba(255,67,56,0.6)' }, '100%': { boxShadow: '0 0 0 16px rgba(255,67,56,0)' } },
        spin:      { 'from': { transform: 'rotate(0deg)' }, 'to': { transform: 'rotate(360deg)' } },
      },
      animation: {
        'slide-up':   'slideUp 0.4s cubic-bezier(0.2, 0.8, 0.2, 1)',
        'fade-in':    'fadeIn 0.3s ease',
        'pop':        'pop 0.5s cubic-bezier(0.3, 1.5, 0.5, 1)',
        'marquee':    'marquee 22s linear infinite',
        'marquee-fast': 'marquee 14s linear infinite',
        'wiggle':     'wiggle 1.6s ease-in-out infinite',
        'pulse-ring': 'pulseRing 1.4s cubic-bezier(0.4,0,0.2,1) infinite',
        'float':      'floatY 3s ease-in-out infinite',
        'bob':        'bob 5s ease-in-out infinite',
        'bob-r':      'bobR 6s ease-in-out infinite',
        'bob-slow':   'bob 7s ease-in-out infinite',
        'ss-float':   'ssFloat 3s ease-in-out infinite alternate',
        'spin-slow':  'spin 12s linear infinite',
      },
      boxShadow: {
        // Bold ink shadow — the signature Paradox 2026 card shadow
        ink:    '4px 4px 0 #181818',
        'ink-sm': '2px 2px 0 #181818',
        'ink-lg': '6px 6px 0 #181818',
        'ink-c1': '4px 4px 0 #FF4338',
        'ink-c2': '4px 4px 0 #FFD23F',
        'ink-c3': '4px 4px 0 #B79CED',
      },
    },
  },
  plugins: [],
}
