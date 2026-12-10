// reset-only scalar encoding v3: expanded value is {4{scalar}}.
module alarm_clock_top (clock,
			key,
			reset,
			time_button,
			alarm_button,
			fastwatch,
			ms_hour,
			ls_hour,
			ms_minute,
			ls_minute,
			alarm_sound);

// Defining the port directions

input clock,
      reset,
      time_button,
      alarm_button,
      fastwatch;

input [3:0] key;

output [7:0] ms_hour,
	     ls_hour,
    	     ms_minute,
	     ls_minute;

output alarm_sound;

wire [1:0] encoded_ms_hour;
wire [3:0] encoded_ls_hour;
wire [2:0] encoded_ms_minute;
wire [3:0] encoded_ls_minute;

// Defining the interconnecting internal wires

wire one_second,
     one_minute;

wire [1:0] current_time_ms_hr;
wire [3:0] current_time_ls_hr;
wire [2:0] current_time_ms_min;
wire [3:0] current_time_ls_min;

// Instantiate lower sub-modules, Use interconnect(Internal) signals for connecting the sub modules

// Instantiate the timing generator module

Timing_Generator time_gen1 (.clock(clock),
.reset(reset),
.fastwatch(fastwatch),
.one_second(one_second),
.one_minute(one_minute));

// Instantiate the counter module

counter counter1 (.one_minute(one_minute),
.clk(clock),
.reset(reset),
.current_time_ms_min(current_time_ms_min),
.current_time_ls_min(current_time_ls_min),
.current_time_ms_hr(current_time_ms_hr),
.current_time_ls_hr(current_time_ls_hr));

// Instantiate the alarm register module



// Instantiate the key register module



// Instantiate the Alarm FSM Controller

Alarm_Controller Alarm_Controller1 (.clock(clock),
.reset(reset),
.one_second(one_second),
.time_button(time_button),
.alarm_button(alarm_button),
.key(key));

// Instantiate the lcd driver 4 module

lcd_driver_4 lcd_display (
			  .current_time_ms_hr(current_time_ms_hr),
			  .current_time_ls_hr(current_time_ls_hr),
			  .current_time_ms_min(current_time_ms_min),
			  .current_time_ls_min(current_time_ls_min),
			  .display_ms_hr(encoded_ms_hour),
			  .display_ls_hr(encoded_ls_hour),
			  .display_ms_min(encoded_ms_minute),
			  .display_ls_min(encoded_ls_minute),
			  .sound_a(alarm_sound)
			  );


// Internal encoding preserves X startup and the original ASCII byte values.
assign ms_hour = {(^{encoded_ms_hour[0], encoded_ms_hour[0]}), (^{encoded_ms_hour[0], encoded_ms_hour[0]}), ~(^{encoded_ms_hour[0], encoded_ms_hour[0]}), ~(^{encoded_ms_hour[0], encoded_ms_hour[0]}), ((encoded_ms_hour == 2'd3) ? 4'hA : {(^{encoded_ms_hour[0], encoded_ms_hour[0]}), (^{encoded_ms_hour[0], encoded_ms_hour[0]}), encoded_ms_hour})};
assign ls_hour = {(^{encoded_ls_hour[0], encoded_ls_hour[0]}), (^{encoded_ls_hour[0], encoded_ls_hour[0]}), ~(^{encoded_ls_hour[0], encoded_ls_hour[0]}), ~(^{encoded_ls_hour[0], encoded_ls_hour[0]}), encoded_ls_hour};
assign ms_minute = {(^{encoded_ms_minute[0], encoded_ms_minute[0]}), (^{encoded_ms_minute[0], encoded_ms_minute[0]}), ~(^{encoded_ms_minute[0], encoded_ms_minute[0]}), ~(^{encoded_ms_minute[0], encoded_ms_minute[0]}), ((encoded_ms_minute == 3'd6) ? 4'hA : {(^{encoded_ms_minute[0], encoded_ms_minute[0]}), encoded_ms_minute})};
assign ls_minute = {(^{encoded_ls_minute[0], encoded_ls_minute[0]}), (^{encoded_ls_minute[0], encoded_ls_minute[0]}), ~(^{encoded_ls_minute[0], encoded_ls_minute[0]}), ~(^{encoded_ls_minute[0], encoded_ls_minute[0]}), encoded_ls_minute};

endmodule

