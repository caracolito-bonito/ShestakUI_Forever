# Druid raid HoT remaining-duration fills

Run `luajit tests/raid-riptide.lua` from the repository root.

Rejuvenation (pink, TOPRIGHT) and Regrowth (green, BOTTOMLEFT), including
existing ranks, use a vertical colored StatusBar bound through the native
aura button's `SetDurationBar`, with Immediate interpolation and RemainingTime
direction. The filled area decreases from full to empty, leaving a dark
background and the existing border. No spell artwork, stack count or numeric
timer is shown. Wild Growth remains a static yellow TOPLEFT square for all
three Forever ranks. Shaman/Priest indicators are unchanged.

The eighth raid-aura configuration field opts into the duration fill; false
in fields six/seven suppresses the cooldown widget and count. Native binding
handles ticking, refreshing, expiration and button reuse. Lua neither reads
nor computes aura durations and adds no OnUpdate handler or scan timer.
This is the same SetDurationBar mechanism already used by Filger bars.

The test runs oUF's real button factory and checks optional-widget absence,
native binding options, colors, positions, ranks and isolation from other
indicators, with global timers both on/off. It does not emulate the client's
native timer animation or secret-value propagation.

In game, reload outside combat, cast both HoTs and watch the colored area
shrink. Refresh each before expiration: the fill should return to full.
Check expiration/removal, raid unit changes and combat. Wild Growth should
stay fully yellow until it expires. Confirm raid clicks still work.
