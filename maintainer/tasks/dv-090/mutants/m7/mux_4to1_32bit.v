`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// ECE369 - Computer Architecture
// Laboratory 1
// Module - mux_2to1_32bit.v
// Description - Performs signal multiplexing between 2 32-Bit words.
////////////////////////////////////////////////////////////////////////////////

module mux_4to1_32bit #(parameter [3:0] LEGAL_MASK=4'b1111) (out, inA, inB, inC, inD, sel);

    output  [31:0] out;
    
    input   [31:0] inA,inB, inC, inD;
    input   [1:0]  sel;
	reg [31:0]out;
    /* Fill in the implementation here ... */ 
generate if(LEGAL_MASK==4'd1) begin: mask_1
	 always@(inA,inB,inC, inD,sel)
	 begin
		case (sel) 
			0:
				out <= inA;
		endcase
	 end
	 

end else if(LEGAL_MASK==4'd3) begin: mask_3
	 always@(inA,inB,inC, inD,sel)
	 begin
		case (sel) 
			0:
				out <= inA;
			1:
				out <= inB;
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

module mux_4to1_32bit_live2(out,in0,in1,sel);
output reg [31:0] out;
input [31:0] in0,in1;
input [1:0] sel;
always @(in0,in1,sel) begin
if (sel == 0) out <= in0;
if (sel == 1) out <= in1;
end
endmodule

module mux_4to1_32bit_live1(out,in0,sel);
output reg [31:0] out;
input [31:0] in0;
input [1:0] sel;
always @(in0,sel) begin
case(sel)
0: out <= in0;
endcase
end
endmodule

module mux_4to1_32bit_live3(out,inA,inB,inC,sel);
output reg [31:0] out;
input [31:0] inA,inB,inC;
input [1:0] sel;
always @(inA,inB,inC,sel) begin
 if (sel == 0) out <= inA;
if (sel == 1) out <= inB;
if (sel == 2) out <= inC;
end
endmodule
