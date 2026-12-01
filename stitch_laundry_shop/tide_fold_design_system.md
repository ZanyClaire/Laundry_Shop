---
name: "Tide & Fold"
description: "A crisp, modern laundry and garment-care design system pairing ocean blue and bright coral accents with adaptive ice-blue light and deep-navy dark surfaces."
---

## Overview

**Tide & Fold** is a modern, multi-platform laundry and garment-care ecosystem built for customers booking pickup and delivery, laundromat self-service users, drivers, and shop staff. The visual language balances effortless calm with energetic clarity: crisp ocean-blue primaries establish trust and cleanliness, while bright coral accents highlight urgent actions, express bookings, and live status.

The system is designed around **Dual-Mode Modernism**—an airy, ice-blue light mode (`#F0F8FF`) anchored by deep charcoal typography (`#1E293B`), paired with a deep-ocean dark mode (`#031427`) that eliminates harsh black glare and transitions smoothly between themes.

## Colors

The palette preserves the core brand anchors—**Ocean Blue** (`#0077B6`), **Bright Coral** (`#FF6B6B`), **Ice Blue** (`#F0F8FF`), and **Charcoal** (`#1E293B`)—alongside WCAG AA contrast-verified semantic roles for both light and dark modes.

- **Primary (Ocean Blue):** Anchors primary actions, active navigation states, and brand trust. Uses `#005D90` for light-mode text-bearing fills to guarantee 4.5:1 contrast with white text, `#0077B6` for brand containers, and `#94CCFF` in dark mode.
- **Secondary (Bright Coral):** Reserved for high-priority highlights, express pickup badges, and secondary CTAs.
- **Surfaces:** Light mode steps outward from Ice Blue (`#F0F8FF`) through crisp white (`#FFFFFF`) elevated cards and soft cool containers (`#E5EEFF`). Dark mode uses deep ocean-navy neutrals (`#031427` to `#1B2B3F`) to prevent halation.

```yaml
colors:
  ocean-blue: "#0077B6"
  bright-coral: "#FF6B6B"
  ice-blue: "#F0F8FF"
  charcoal: "#1E293B"
  success: "#0D9488"
  warning: "#D97706"
  light:
    primary: "#005D90"
    on-primary: "#FFFFFF"
    primary-container: "#0077B6"
    on-primary-container: "#F3F7FF"
    secondary: "#AE2F34"
    on-secondary: "#FFFFFF"
    secondary-container: "#FF6B6B"
    on-secondary-container: "#6D0010"
    tertiary: "#864A00"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#A95F00"
    on-tertiary-container: "#FFF6F1"
    error: "#BF0715"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000B"
    background: "#F0F8FF"
    on-background: "#1E293B"
    surface: "#F0F8FF"
    surface-dim: "#CBDBF5"
    surface-bright: "#F8F9FF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#EFF4FF"
    surface-container: "#E5EEFF"
    surface-container-high: "#DCE9FF"
    surface-container-highest: "#D3E4FE"
    on-surface: "#1E293B"
    surface-variant: "#DCE3EE"
    on-surface-variant: "#404850"
    outline: "#707881"
    outline-variant: "#BFC7D1"
    inverse-surface: "#213145"
    inverse-on-surface: "#EAF1FF"
    inverse-primary: "#94CCFF"
  dark:
    primary: "#94CCFF"
    on-primary: "#003352"
    primary-container: "#0077B6"
    on-primary-container: "#F3F7FF"
    secondary: "#FFB3B0"
    on-secondary: "#68000F"
    secondary-container: "#901822"
    on-secondary-container: "#FF9E9B"
    tertiary: "#FFB877"
    on-tertiary: "#4B2700"
    tertiary-container: "#A95F00"
    on-tertiary-container: "#FFF6F1"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000B"
    on-error-container: "#FFDAD6"
    background: "#031427"
    on-background: "#D3E4FE"
    surface: "#031427"
    surface-dim: "#031427"
    surface-bright: "#2A3A4F"
    surface-container-lowest: "#000F21"
    surface-container-low: "#0B1C30"
    surface-container: "#102034"
    surface-container-high: "#1B2B3F"
    surface-container-highest: "#26364A"
    on-surface: "#D3E4FE"
    surface-variant: "#404850"
    on-surface-variant: "#BFC7D1"
    outline: "#8A919B"
    outline-variant: "#404850"
    inverse-surface: "#D3E4FE"
    inverse-on-surface: "#213145"
    inverse-primary: "#006399"
```

## Typography

**Alata** brings geometric warmth and approachable clarity to headlines, paired with **Instrument Sans** for crisp, high-legibility UI copy and **Source Code Pro** for order numbers, machine IDs, weights, and pricing figures.

```yaml
typography:
  display-lg:
    fontFamily: "Alata"
    fontSize: 48px
    fontWeight: 400
    lineHeight: 56px
    letterSpacing: -0.75px
  display-lg-mobile:
    fontFamily: "Alata"
    fontSize: 32px
    fontWeight: 400
    lineHeight: 40px
    letterSpacing: -0.5px
  headline-lg:
    fontFamily: "Alata"
    fontSize: 36px
    fontWeight: 400
    lineHeight: 44px
    letterSpacing: -0.5px
  headline-lg-mobile:
    fontFamily: "Alata"
    fontSize: 28px
    fontWeight: 400
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Alata"
    fontSize: 24px
    fontWeight: 400
    lineHeight: 32px
    letterSpacing: -0.25px
  title-lg:
    fontFamily: "Instrument Sans"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0px
  title-md:
    fontFamily: "Instrument Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Instrument Sans"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.2px
  mono-md:
    fontFamily: "Source Code Pro"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0px
  mono-sm:
    fontFamily: "Source Code Pro"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

The layout uses a **Fluid Grid** on mobile (`390px`, 16px outer padding, 12px–16px card gaps) and a **12-Column Centered Container** on desktop (`1280px` max-width with 32px gutters). Every spacing step follows a strict 4px/8px grid.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 48px
  page-margin: 24px
```

## Elevation & Depth

Hierarchy is communicated through **tonal surface layering** paired with subtle low-opacity cool-tinted borders (`outline-variant`). Cards sit on `surface-container-lowest` (`#FFFFFF` in light, `#000F21` in dark) over `surface` (`#F0F8FF` in light, `#031427` in dark) with soft ambient shadows only on floating docks, sticky headers, and primary CTAs.

## Shapes

Generous, friendly curvature echoes folded linens and water droplets: pill-shaped buttons and status chips (`9999px`), soft `16px`–`24px` cards, and `12px` form controls.

```yaml
rounded:
  sm: 6px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Transitions are fluid, responsive, and GPU-composited (`transform`, `opacity`, `background-color`, `color`, `border-color`). Light-to-dark mode switches animate smoothly over `300ms` so the eyes adjust comfortably, while button presses and tab switches land within `150ms`.

```yaml
motion:
  state-change:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  theme-switch:
    duration: 300ms
    delay: 0ms
    timingFunction: ease-in-out
  surface-enter:
    duration: 280ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

Copy is **warm, practical, and reassuring**. Use sentence case across headings, buttons, and labels. Action buttons name the exact outcome (`Schedule Pickup`, `Download iOS App`, `Track Order #TF-4082`) rather than generic labels like `Submit` or `Continue`. Weights (`lb` / `kg`), prices, and pickup windows use `tabular-nums` monospace or aligned numerals.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
