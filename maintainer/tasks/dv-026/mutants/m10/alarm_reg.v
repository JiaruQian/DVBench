// reset-only scalar encoding v3: expanded value is {4{scalar}}.
module alarm_reg (clock, reset, alarm_time_ms_hr, alarm_time_ls_hr, alarm_time_ms_min, alarm_time_ls_min);

// Defining the port Directions







input clock;
input reset;

output reg alarm_time_ms_hr;
output reg alarm_time_ls_hr;
output reg alarm_time_ms_min;
output reg alarm_time_ls_min;

// Loadable Registers which stores alarm_time

always @( posedge clock or posedge reset)
  begin
	// Upon reset, store reset value (1'b0) to the alarm_time registers
	if (reset)
	 begin
	   alarm_time_ms_hr   <= 1'b0;
	   alarm_time_ls_hr   <= 1'b0;
           alarm_time_ms_min  <= 1'b0;
	   alarm_time_ls_min  <= 1'b0;
	 end

	// If no reset, check for load_new_alarm signal and load_new_alarm time to alarm_time registers
	// Native controller leaves this guard Z: its true arm is unreachable.

  end

endmodule
