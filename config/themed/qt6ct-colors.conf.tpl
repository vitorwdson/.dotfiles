; qt6ct color scheme generated from the active theme's colors.toml by
; omarchy-theme-set-templates on every omarchy-theme-set. qt6ct.conf (written by
; config/omarchy/hooks/theme-set) points color_scheme_path at this file.
;
; Each list holds one color per QPalette::ColorRole, in enum order:
;  0 WindowText   1 Button      2 Light          3 Midlight     4 Dark
;  5 Mid          6 Text        7 BrightText     8 ButtonText   9 Base
; 10 Window      11 Shadow     12 Highlight     13 HighlightedText
; 14 Link        15 LinkVisited 16 AlternateBase 17 NoRole
; 18 ToolTipBase 19 ToolTipText 20 PlaceholderText 21 Accent
[ColorScheme]
active_colors={{ foreground }}, {{ lighter_background }}, {{ mix lighter_background foreground 25% }}, {{ mix lighter_background foreground 12% }}, {{ darker_background }}, {{ mix lighter_background darker_background 50% }}, {{ foreground }}, {{ bright_foreground }}, {{ foreground }}, {{ dark_background }}, {{ background }}, {{ darker_background }}, {{ accent }}, {{ background }}, {{ blue }}, {{ magenta }}, {{ mix dark_background lighter_background 50% }}, {{ background }}, {{ lighter_background }}, {{ foreground }}, {{ mix foreground background 45% }}, {{ accent }}
inactive_colors={{ foreground }}, {{ lighter_background }}, {{ mix lighter_background foreground 25% }}, {{ mix lighter_background foreground 12% }}, {{ darker_background }}, {{ mix lighter_background darker_background 50% }}, {{ foreground }}, {{ bright_foreground }}, {{ foreground }}, {{ dark_background }}, {{ background }}, {{ darker_background }}, {{ accent }}, {{ background }}, {{ blue }}, {{ magenta }}, {{ mix dark_background lighter_background 50% }}, {{ background }}, {{ lighter_background }}, {{ foreground }}, {{ mix foreground background 45% }}, {{ accent }}
disabled_colors={{ mix foreground background 55% }}, {{ lighter_background }}, {{ mix lighter_background foreground 25% }}, {{ mix lighter_background foreground 12% }}, {{ darker_background }}, {{ mix lighter_background darker_background 50% }}, {{ mix foreground background 55% }}, {{ mix foreground background 55% }}, {{ mix foreground background 55% }}, {{ dark_background }}, {{ background }}, {{ darker_background }}, {{ selection }}, {{ mix foreground background 55% }}, {{ mix blue background 50% }}, {{ mix magenta background 50% }}, {{ mix dark_background lighter_background 50% }}, {{ background }}, {{ lighter_background }}, {{ mix foreground background 55% }}, {{ mix foreground background 65% }}, {{ selection }}
