`timescale 1ns/1ps
module CKLNQD12 #(parameter bit TIE_TE_LOW = 1'b0)(input logic TE,CP,E,output wire Q);
logic held_enable;
generate if (TIE_TE_LOW) begin : fixed_test_enable
  // Keep Z-to-X coercion and the original transparent-low latch.
  always @* if(!CP)held_enable=E|1'b0;
end else begin : variable_test_enable
  always @* if(!CP)held_enable=E|TE;
end endgenerate
assign Q=CP&held_enable;
endmodule
