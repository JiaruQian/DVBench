// reset-only scalar encoding v3: expanded value is {4{scalar}}.
module lcd_driver_4 (current_time_ms_hr, current_time_ls_hr, current_time_ms_min, current_time_ls_min, display_ms_hr, display_ls_hr, display_ms_min, display_ls_min, sound_a);

// Defining the input and output port directions





input [1:0] current_time_ms_hr;
input [3:0] current_time_ls_hr;
input [2:0] current_time_ms_min;
input [3:0] current_time_ls_min;






output [1:0] display_ms_hr;
output [2:0] display_ms_min;
output [3:0] display_ls_hr, display_ls_min;

output sound_a;

wire sound_alarm1,sound_alarm2,sound_alarm3,sound_alarm4;

// Assert sound_a when all 4 digits matches

assign sound_a = sound_alarm1 & sound_alarm2 & sound_alarm3 & sound_alarm4;

// Instantiate lcd_driver as MS_HR_display

lcd_driver #(.DIGIT_MAX(2)) MS_HR (
		  .current_time(current_time_ms_hr),
		  .display_time(display_ms_hr),
		  .sound_alarm(sound_alarm1));

// Instantiate lcd_driver as LS_HR_display

lcd_driver LS_HR (
		  .current_time(current_time_ls_hr),
		  .display_time(display_ls_hr),
		  .sound_alarm(sound_alarm2));

// Instantiate lcd_driver as MS_MIN_display

lcd_driver #(.DIGIT_MAX(5)) MS_MIN (
		  .current_time(current_time_ms_min),
		  .display_time(display_ms_min),
		  .sound_alarm(sound_alarm3));

// Instantiate lcd_driver as MS_HR_display

lcd_driver LS_MIN (
		  .current_time(current_time_ls_min),
		  .display_time(display_ls_min),
		  .sound_alarm(sound_alarm4));

endmodule

