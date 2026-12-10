// reset-only scalar encoding v3: expanded value is {4{scalar}}.
module lcd_driver #(parameter DIGIT_MAX=9, parameter DIGIT_WIDTH=(DIGIT_MAX==2 ? 2 : (DIGIT_MAX==5 ? 3 : 4))) (current_time, display_time, sound_alarm);

// Defining input and output ports direction



input [DIGIT_WIDTH-1:0] current_time;

output [DIGIT_WIDTH-1:0] display_time;
reg [DIGIT_WIDTH-1:0] display_encoding;
assign display_time = display_encoding;
output reg sound_alarm;

localparam [3:0] show_alarm = 4'b000z;
localparam show_new_time = 1'bz;

// Defining the internal signals

reg [DIGIT_WIDTH-1:0] display_value;

// Define the parameter constants to represent LCD numbers

parameter ZERO	  = 8'h30;
parameter ONE	  = 8'h31;
parameter TWO	  = 8'h32;
parameter THREE	  = 8'h33;
parameter FOUR	  = 8'h34;
parameter FIVE	  = 8'h35;
parameter SIX	  = 8'h36;
parameter SEVEN	  = 8'h37;
parameter EIGHT	  = 8'h38;
parameter NINE	  = 8'h39;
parameter ERROR	  = 8'h3A;

// Logic for choosing for which time to display

always @( current_time or show_alarm or show_new_time )
  begin
	// Displays the key_time, alarm_time or current_time as per the control signals
	
	// Both native controller selects are Z; procedural if never takes either.
	display_value = current_time;

	// Generates sound alarm logic i.e. when current_time is equal to alarm_time
	
	if (current_time == 4'b0000)
		sound_alarm = 1'b1;
	else
		sound_alarm = 1'b0;
	end

// Decoder Logic

// Native counter invariants: hour tens 0..2, minute tens 0..5.
// Preserve the exact sensitivity and default (including X) branch.
generate if (DIGIT_MAX==2) begin : hour_tens_decoder
always @(display_value)
  begin
	case (display_value)
		4'd0 : display_encoding = ZERO[DIGIT_WIDTH-1:0];
		4'd1 : display_encoding = ONE[DIGIT_WIDTH-1:0];
		4'd2 : display_encoding = TWO[DIGIT_WIDTH-1:0];
	     default : display_encoding = (DIGIT_MAX==2 ? 4'd3 : (DIGIT_MAX==5 ? 4'd6 : ERROR[3:0]));
	endcase
  end
end else if (DIGIT_MAX==5) begin : minute_tens_decoder
always @(display_value)
  begin
	case (display_value)
		4'd0 : display_encoding = ZERO[DIGIT_WIDTH-1:0];
		4'd1 : display_encoding = ONE[DIGIT_WIDTH-1:0];
		4'd2 : display_encoding = TWO[DIGIT_WIDTH-1:0];
		4'd3 : display_encoding = THREE[DIGIT_WIDTH-1:0];
		4'd4 : display_encoding = FOUR[DIGIT_WIDTH-1:0];
		4'd5 : display_encoding = FIVE[DIGIT_WIDTH-1:0];
	     default : display_encoding = (DIGIT_MAX==2 ? 4'd3 : (DIGIT_MAX==5 ? 4'd6 : ERROR[3:0]));
	endcase
  end
end else begin : full_digit_decoder
always @(display_value)
  begin
	case (display_value)
		4'd0 : display_encoding = ZERO[DIGIT_WIDTH-1:0];
		4'd1 : display_encoding = ONE[DIGIT_WIDTH-1:0];
		4'd2 : display_encoding = TWO[DIGIT_WIDTH-1:0];
		4'd3 : display_encoding = THREE[DIGIT_WIDTH-1:0];
		4'd4 : display_encoding = FOUR[DIGIT_WIDTH-1:0];
		4'd5 : display_encoding = FIVE[DIGIT_WIDTH-1:0];
		4'd6 : display_encoding = SIX[DIGIT_WIDTH-1:0];
		4'd7 : display_encoding = SEVEN[DIGIT_WIDTH-1:0];
		4'd8 : display_encoding = EIGHT[DIGIT_WIDTH-1:0];
		4'd9 : display_encoding = NINE[DIGIT_WIDTH-1:0];
	     default : display_encoding = (DIGIT_MAX==2 ? 4'd3 : (DIGIT_MAX==5 ? 4'd6 : ERROR[3:0]));
	endcase
  end
end endgenerate

endmodule
