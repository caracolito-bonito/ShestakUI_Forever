# Druid raid HoT remaining-duration fills

Run `luajit tests/raid-riptide.lua` from the repository root.

Rejuvenation (pink, TOPRIGHT) and Regrowth (green, BOTTOMLEFT), including
existing ranks, use a colored radial Cooldown bound through the native
aura button's `SetDurationCooldown`. A blank swipe texture tinted pink/green,
with reverse disabled, decreases from full to empty like a normal cooldown.
Edge, bling and numeric countdown are disabled. The existing border and dark
background remain. No spell artwork, stack count or numeric
timer is shown. Wild Growth remains a static yellow TOPLEFT square for all
three Forever ranks. Shaman/Priest indicators are unchanged.

The eighth raid-aura configuration field opts into the duration fill; false
in fields six/seven suppresses oUF's default cooldown widget and count. The
colored custom cooldown is created instead; it is not globally skinned. Native binding
handles ticking, refreshing, expiration and button reuse. Lua neither reads
nor computes aura durations and adds no OnUpdate handler or scan timer.
This uses the same native duration-cooldown binding as ordinary oUF auras.

The test runs oUF's real button factory and checks optional-widget absence,
native cooldown binding, swipe flags, colors, positions, ranks and isolation from other
indicators, with global timers both on/off. It does not emulate the client's
native timer animation or secret-value propagation.

In game, reload outside combat, cast both HoTs and watch the colored area
shrink radially (not vertically). Refresh each before expiration: the fill should return to full.
Check expiration/removal, raid unit changes and combat. Wild Growth should
stay fully yellow until it expires. Confirm raid clicks still work.
