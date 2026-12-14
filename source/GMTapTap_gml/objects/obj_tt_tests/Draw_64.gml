draw_set_font(-1);
draw_set_halign(fa_left); draw_set_valign(fa_top);
draw_set_colour(failed > 0 ? c_red : (done ? c_lime : c_white));
draw_text(20, 10, "GMTapTap autotest - " + platform + ": " + string(passed) + " passed, " + string(failed) + " failed, "
    + string(skipped) + " skipped" + (done ? " (done)" : ""));
draw_set_colour(c_white);
var _n = array_length(lines), _first = max(0, _n - 27);
for (var _i = _first; _i < _n; _i++)
{
    var _s = lines[_i];
    draw_set_colour(string_pos("FAIL", _s) == 1 ? c_red : c_white);
    draw_text(20, 40 + (_i - _first) * 25, string_copy(_s, 1, 140));
}
