// reset-only scalar encoding v3: expanded value is {4{scalar}}.
module keyreg (reset, clock, key_buffer_ls_min, key_buffer_ms_min, key_buffer_ls_hr, key_buffer_ms_hr);

// Defining the port Directions
   
   input reset, clock;

   

   output reg key_buffer_ls_min;
output reg key_buffer_ms_min;
output reg key_buffer_ls_hr;
output reg key_buffer_ms_hr;


/*  This procedure stores the last 4 keys passed. The FSM block detects the new key value
    and triggers th shift pulse to shift in the new key value.*/

// Procedural Block

always @(posedge clock or posedge reset)
begin 
   // For the Asynchronous reset, reset the key_buffer output register to 1'b0
   if(reset)
   begin
	key_buffer_ls_min <= 1'b0;
	key_buffer_ms_min <= 1'b0;
	key_buffer_ls_hr  <= 1'b0;
	key_buffer_ms_hr  <= 1'b0;
   end
   // Else if there is a shift, perform left shift from LS_MIN to MS_HR 
   // Native controller leaves this guard Z: its true arm is unreachable.


end

endmodule
   
