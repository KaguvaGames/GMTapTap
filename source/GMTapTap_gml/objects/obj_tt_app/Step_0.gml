if (!mouse_check_button_pressed(mb_left)) exit;
var _mx = device_mouse_x_to_gui(0), _my = device_mouse_y_to_gui(0);
for (var _i = 0; _i < array_length(buttons); _i++)
{
    var _y = 70 + _i * 44;
    if (_mx >= 20 && _mx <= 400 && _my >= _y && _my <= _y + 38) { buttons[_i].run(); break; }
}
