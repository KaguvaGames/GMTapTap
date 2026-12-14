draw_set_font(-1);
draw_set_halign(fa_left); draw_set_valign(fa_middle);
draw_set_colour(c_white);
draw_text(20, 30, "GMTapTap demo - " + tt_platform());
var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
for (var _i = 0; _i < array_length(buttons); _i++)
{
    var _y = 70 + _i * 44;
    var _hot = _mx >= 20 && _mx <= 400 && _my >= _y && _my <= _y + 38;
    draw_set_colour(_hot ? make_colour_rgb(60, 110, 190) : make_colour_rgb(40, 60, 90));
    draw_roundrect(20, _y, 400, _y + 38, false);
    draw_set_colour(c_white);
    draw_text(34, _y + 19, buttons[_i].text);
}
draw_set_valign(fa_top);
for (var _j = 0; _j < array_length(lines); _j++) draw_text(430, 60 + _j * 25, string_copy(lines[_j], 1, 120));
