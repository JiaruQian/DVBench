`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// ECE369 - Computer Architecture
// Laboratory 1
// Module - mux_2to1_32bit.v
// Description - Performs signal multiplexing between 2 32-Bit words.
////////////////////////////////////////////////////////////////////////////////

module mux_4to1_5bit #(parameter [3:0] LEGAL_MASK=4'b1111) (out, inA, inB, inC, inD, sel);

    output  [4:0] out;
    
    input   [4:0] inA,inB, inC, inD;
    input   [1:0]  sel;
	reg [4:0]out;
    /* Fill in the implementation here ... */ 
generate if(LEGAL_MASK==4'd1) begin: mask_1
	 always@(inA,inB,inC, inD,sel)
	 begin
		case (sel) 
			0:
				out <= inA;
		endcase
	 end
	 

end else begin: all_inputs
	 always@(inA,inB,inC, inD,sel)
	 begin
		case (sel) 
			0:
				out <= inA;
			1:
				out <= inB;
			2:
				out <= inC;
			3:
				out <= inD;
		endcase
	 end
	 

end endgenerate

endmodule

module mux_4to1_5bit_live1(out,in0,sel);
output reg [4:0] out;
input [4:0] in0;
input [1:0] sel;
always @(in0,sel) begin
case(sel)
0: out <= in0;
endcase
end
endmodule
