`timescale 1ns/1ps
`default_nettype none
module kogge_stone_adder_48 #(
 parameter int unsigned WIDTH=48,
 parameter logic [WIDTH-1:0] A_ZERO='0,
 parameter logic [WIDTH-1:0] B_ZERO='0,
 parameter int CIN_CONST=-1
)(input logic [WIDTH-1:0] a_i,b_i,input logic cin_i,output logic [WIDTH-1:0] sum_o);
 // Retain vector XOR/AND semantics and original vector datapath granularity.
 // Static carry reduction uses literal call-site padding only.
 wire [WIDTH-1:0] propagate,generate_bits,carry;
 assign propagate=a_i^b_i;
 assign generate_bits=a_i&b_i;
 if(CIN_CONST==0) assign carry[0]=1'b0;
 else if(CIN_CONST==1) assign carry[0]=1'b1;
 else assign carry[0]=cin_i;
 for(genvar i=0;i<WIDTH-1;i++)begin:bitslice
  if(i==0 && CIN_CONST==0) assign carry[i+1]=generate_bits[i];
  else if(i==0 && CIN_CONST==1) assign carry[i+1]=generate_bits[i]|propagate[i];
  else if(A_ZERO[i] && B_ZERO[i]) assign carry[i+1]=1'b0;
  else if(A_ZERO[i] || B_ZERO[i]) assign carry[i+1]=propagate[i]&carry[i];
  else assign carry[i+1]=generate_bits[i]|(propagate[i]&carry[i]);
 end
 assign sum_o=propagate^carry;
endmodule
`default_nettype wire


module sigmoid_adder_w10_a200_b200_cn1(input wire[8:0] a_i,input wire[8:0] b_i,input wire cin_i,output wire[9:0] sum_o);
wire[8:0] p;
assign p={a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[8:0] g;
assign g={a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} & {b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[8:0] c;
assign {c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0]} = {g[8], g[7], g[6], g[5], g[4], g[3], g[2], g[1], g[0]}|({p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]}&{c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], cin_i});
assign sum_o={1'b0, p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], cin_i};
endmodule

module sigmoid_adder_w11_a400_b400_cn1(input wire[9:0] a_i,input wire[9:0] b_i,input wire cin_i,output wire[10:0] sum_o);
wire[9:0] p;
assign p={a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[9:0] g;
assign g={a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} & {b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[9:0] c;
assign {c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0]} = {g[9], g[8], g[7], g[6], g[5], g[4], g[3], g[2], g[1], g[0]}|({p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]}&{c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], cin_i});
assign sum_o={1'b0, p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], cin_i};
endmodule

module sigmoid_adder_w13_a0_b1ff0_c0(input wire[12:0] a_i,input wire[3:0] b_i,output wire[12:0] sum_o);
wire[12:0] p;
assign p={a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, b_i[3], b_i[2], b_i[1], b_i[0]};
wire[3:0] g;
assign g={a_i[3], a_i[2], a_i[1], a_i[0]} & {b_i[3], b_i[2], b_i[1], b_i[0]};
wire[10:0] c;
assign {c[2], c[1], c[0]} = {g[3], g[2], g[1]}|({p[3], p[2], p[1]}&{c[1], c[0], g[0]});
assign {c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3]} = {p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4]}&{c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2]};
assign sum_o={p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0], 1'b0};
endmodule

module sigmoid_adder_w13_a1000_b1000_c0(input wire[11:0] a_i,input wire[11:0] b_i,output wire[12:0] sum_o);
wire[11:0] p;
assign p={a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[11:0] g;
assign g={a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} & {b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[10:0] c;
assign {c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0]} = {g[11], g[10], g[9], g[8], g[7], g[6], g[5], g[4], g[3], g[2], g[1]}|({p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1]}&{c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0]});
assign sum_o={1'b0, p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0], 1'b0};
endmodule

module sigmoid_adder_w13_a1e00_b1f_c0(input wire[8:0] a_i,input wire[7:0] b_i,output wire[12:0] sum_o);
wire[12:0] p;
assign p={1'b0, 1'b0, 1'b0, 1'b0, a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
wire[3:0] g;
assign g={a_i[8], a_i[7], a_i[6], a_i[5]} & {b_i[3], b_i[2], b_i[1], b_i[0]};
wire[5:0] c;
assign {c[2], c[1], c[0]} = {g[3], g[2], g[1]}|({p[8], p[7], p[6]}&{c[1], c[0], g[0]});
assign {c[5], c[4], c[3]} = {p[11], p[10], p[9]}&{c[4], c[3], c[2]};
assign sum_o={p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[5], c[4], c[3], c[2], c[1], c[0], g[0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
endmodule

module sigmoid_adder_w14_a3e00_b1f_c0(input wire[8:0] a_i,input wire[8:0] b_i,output wire[13:0] sum_o);
wire[13:0] p;
assign p={1'b0, 1'b0, 1'b0, 1'b0, 1'b0, a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
wire[3:0] g;
assign g={a_i[8], a_i[7], a_i[6], a_i[5]} & {b_i[3], b_i[2], b_i[1], b_i[0]};
wire[6:0] c;
assign {c[2], c[1], c[0]} = {g[3], g[2], g[1]}|({p[8], p[7], p[6]}&{c[1], c[0], g[0]});
assign {c[6], c[5], c[4], c[3]} = {p[12], p[11], p[10], p[9]}&{c[5], c[4], c[3], c[2]};
assign sum_o={p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
endmodule

module sigmoid_adder_w23_a0_b0_c1(input wire[22:0] a_i,input wire[22:0] b_i,output wire[22:0] sum_o);
wire[22:0] p;
assign p={a_i[22], a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {b_i[22], b_i[21], b_i[20], b_i[19], b_i[18], b_i[17], b_i[16], b_i[15], b_i[14], b_i[13], b_i[12], b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[21:0] g;
assign g={a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} & {b_i[21], b_i[20], b_i[19], b_i[18], b_i[17], b_i[16], b_i[15], b_i[14], b_i[13], b_i[12], b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[21:0] c;
assign c[0] = g[0]|p[0];
assign {c[21], c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1]} = {g[21], g[20], g[19], g[18], g[17], g[16], g[15], g[14], g[13], g[12], g[11], g[10], g[9], g[8], g[7], g[6], g[5], g[4], g[3], g[2], g[1]}|({p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1]}&{c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0]});
assign sum_o={p[22], p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[21], c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], 1'b1};
endmodule

module sigmoid_adder_w23_a780000_b7ffffe_c0(input wire[18:0] a_i,input wire[0:0] b_i,output wire[22:0] sum_o);
wire[18:0] p;
assign p={a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, b_i[0]};
wire[0:0] g;
assign g=a_i[0] & b_i[0];
wire[17:0] c;
assign {c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0]} = {p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1]}&{c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0]};
assign sum_o={1'b0, 1'b0, 1'b0, 1'b0, p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {1'b0, 1'b0, 1'b0, c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0], 1'b0};
endmodule

module sigmoid_adder_w24_a0_b0_c0(input wire[23:0] a_i,input wire[23:0] b_i,output wire[23:0] sum_o);
wire[23:0] p;
assign p={a_i[23], a_i[22], a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {b_i[23], b_i[22], b_i[21], b_i[20], b_i[19], b_i[18], b_i[17], b_i[16], b_i[15], b_i[14], b_i[13], b_i[12], b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[22:0] g;
assign g={a_i[22], a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} & {b_i[22], b_i[21], b_i[20], b_i[19], b_i[18], b_i[17], b_i[16], b_i[15], b_i[14], b_i[13], b_i[12], b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[21:0] c;
assign {c[21], c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0]} = {g[22], g[21], g[20], g[19], g[18], g[17], g[16], g[15], g[14], g[13], g[12], g[11], g[10], g[9], g[8], g[7], g[6], g[5], g[4], g[3], g[2], g[1]}|({p[22], p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1]}&{c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0]});
assign sum_o={p[23], p[22], p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[21], c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0], 1'b0};
endmodule

module sigmoid_adder_w24_a0_b0_c1(input wire[23:0] a_i,input wire[23:0] b_i,output wire[23:0] sum_o);
wire[23:0] p;
assign p={a_i[23], a_i[22], a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {b_i[23], b_i[22], b_i[21], b_i[20], b_i[19], b_i[18], b_i[17], b_i[16], b_i[15], b_i[14], b_i[13], b_i[12], b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[22:0] g;
assign g={a_i[22], a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} & {b_i[22], b_i[21], b_i[20], b_i[19], b_i[18], b_i[17], b_i[16], b_i[15], b_i[14], b_i[13], b_i[12], b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[22:0] c;
assign c[0] = g[0]|p[0];
assign {c[22], c[21], c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1]} = {g[22], g[21], g[20], g[19], g[18], g[17], g[16], g[15], g[14], g[13], g[12], g[11], g[10], g[9], g[8], g[7], g[6], g[5], g[4], g[3], g[2], g[1]}|({p[22], p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1]}&{c[21], c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0]});
assign sum_o={p[23], p[22], p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[22], c[21], c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], 1'b1};
endmodule

module sigmoid_adder_w24_ac00000_bfffffe_c0(input wire[21:0] a_i,input wire[0:0] b_i,output wire[23:0] sum_o);
wire[21:0] p;
assign p={a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, b_i[0]};
wire[0:0] g;
assign g=a_i[0] & b_i[0];
wire[20:0] c;
assign {c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0]} = {p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1]}&{c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0]};
assign sum_o={1'b0, 1'b0, p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {1'b0, c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0], 1'b0};
endmodule

module sigmoid_adder_w24_af80000_bfffffe_c0(input wire[18:0] a_i,input wire[0:0] b_i,output wire[23:0] sum_o);
wire[18:0] p;
assign p={a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, b_i[0]};
wire[0:0] g;
assign g=a_i[0] & b_i[0];
wire[17:0] c;
assign {c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0]} = {p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1]}&{c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0]};
assign sum_o={1'b0, 1'b0, 1'b0, 1'b0, 1'b0, p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {1'b0, 1'b0, 1'b0, 1'b0, c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0], 1'b0};
endmodule

module sigmoid_adder_w31_a7f000000_b7f_c0(input wire[23:0] a_i,input wire[23:0] b_i,output wire[30:0] sum_o);
wire[30:0] p;
assign p={1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, a_i[23], a_i[22], a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {b_i[23], b_i[22], b_i[21], b_i[20], b_i[19], b_i[18], b_i[17], b_i[16], b_i[15], b_i[14], b_i[13], b_i[12], b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
wire[16:0] g;
assign g={a_i[23], a_i[22], a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7]} & {b_i[16], b_i[15], b_i[14], b_i[13], b_i[12], b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[21:0] c;
assign {c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0]} = {g[16], g[15], g[14], g[13], g[12], g[11], g[10], g[9], g[8], g[7], g[6], g[5], g[4], g[3], g[2], g[1]}|({p[23], p[22], p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8]}&{c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0]});
assign {c[21], c[20], c[19], c[18], c[17], c[16]} = {p[29], p[28], p[27], p[26], p[25], p[24]}&{c[20], c[19], c[18], c[17], c[16], c[15]};
assign sum_o={p[30], p[29], p[28], p[27], p[26], p[25], p[24], p[23], p[22], p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[21], c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
endmodule

module sigmoid_adder_w38_a3f80000000_b3fff_c0(input wire[30:0] a_i,input wire[23:0] b_i,output wire[37:0] sum_o);
wire[37:0] p;
assign p={1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, a_i[30], a_i[29], a_i[28], a_i[27], a_i[26], a_i[25], a_i[24], a_i[23], a_i[22], a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {b_i[23], b_i[22], b_i[21], b_i[20], b_i[19], b_i[18], b_i[17], b_i[16], b_i[15], b_i[14], b_i[13], b_i[12], b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
wire[16:0] g;
assign g={a_i[30], a_i[29], a_i[28], a_i[27], a_i[26], a_i[25], a_i[24], a_i[23], a_i[22], a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14]} & {b_i[16], b_i[15], b_i[14], b_i[13], b_i[12], b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[21:0] c;
assign {c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0]} = {g[16], g[15], g[14], g[13], g[12], g[11], g[10], g[9], g[8], g[7], g[6], g[5], g[4], g[3], g[2], g[1]}|({p[30], p[29], p[28], p[27], p[26], p[25], p[24], p[23], p[22], p[21], p[20], p[19], p[18], p[17], p[16], p[15]}&{c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0]});
assign {c[21], c[20], c[19], c[18], c[17], c[16]} = {p[36], p[35], p[34], p[33], p[32], p[31]}&{c[20], c[19], c[18], c[17], c[16], c[15]};
assign sum_o={p[37], p[36], p[35], p[34], p[33], p[32], p[31], p[30], p[29], p[28], p[27], p[26], p[25], p[24], p[23], p[22], p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[21], c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0], 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
endmodule

module sigmoid_adder_w48_a0_b0_c0(input wire[47:0] a_i,input wire[47:0] b_i,output wire[47:0] sum_o);
wire[47:0] p;
assign p={a_i[47], a_i[46], a_i[45], a_i[44], a_i[43], a_i[42], a_i[41], a_i[40], a_i[39], a_i[38], a_i[37], a_i[36], a_i[35], a_i[34], a_i[33], a_i[32], a_i[31], a_i[30], a_i[29], a_i[28], a_i[27], a_i[26], a_i[25], a_i[24], a_i[23], a_i[22], a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {b_i[47], b_i[46], b_i[45], b_i[44], b_i[43], b_i[42], b_i[41], b_i[40], b_i[39], b_i[38], b_i[37], b_i[36], b_i[35], b_i[34], b_i[33], b_i[32], b_i[31], b_i[30], b_i[29], b_i[28], b_i[27], b_i[26], b_i[25], b_i[24], b_i[23], b_i[22], b_i[21], b_i[20], b_i[19], b_i[18], b_i[17], b_i[16], b_i[15], b_i[14], b_i[13], b_i[12], b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[46:0] g;
assign g={a_i[46], a_i[45], a_i[44], a_i[43], a_i[42], a_i[41], a_i[40], a_i[39], a_i[38], a_i[37], a_i[36], a_i[35], a_i[34], a_i[33], a_i[32], a_i[31], a_i[30], a_i[29], a_i[28], a_i[27], a_i[26], a_i[25], a_i[24], a_i[23], a_i[22], a_i[21], a_i[20], a_i[19], a_i[18], a_i[17], a_i[16], a_i[15], a_i[14], a_i[13], a_i[12], a_i[11], a_i[10], a_i[9], a_i[8], a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} & {b_i[46], b_i[45], b_i[44], b_i[43], b_i[42], b_i[41], b_i[40], b_i[39], b_i[38], b_i[37], b_i[36], b_i[35], b_i[34], b_i[33], b_i[32], b_i[31], b_i[30], b_i[29], b_i[28], b_i[27], b_i[26], b_i[25], b_i[24], b_i[23], b_i[22], b_i[21], b_i[20], b_i[19], b_i[18], b_i[17], b_i[16], b_i[15], b_i[14], b_i[13], b_i[12], b_i[11], b_i[10], b_i[9], b_i[8], b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[45:0] c;
assign {c[45], c[44], c[43], c[42], c[41], c[40], c[39], c[38], c[37], c[36], c[35], c[34], c[33], c[32], c[31], c[30], c[29], c[28], c[27], c[26], c[25], c[24], c[23], c[22], c[21], c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0]} = {g[46], g[45], g[44], g[43], g[42], g[41], g[40], g[39], g[38], g[37], g[36], g[35], g[34], g[33], g[32], g[31], g[30], g[29], g[28], g[27], g[26], g[25], g[24], g[23], g[22], g[21], g[20], g[19], g[18], g[17], g[16], g[15], g[14], g[13], g[12], g[11], g[10], g[9], g[8], g[7], g[6], g[5], g[4], g[3], g[2], g[1]}|({p[46], p[45], p[44], p[43], p[42], p[41], p[40], p[39], p[38], p[37], p[36], p[35], p[34], p[33], p[32], p[31], p[30], p[29], p[28], p[27], p[26], p[25], p[24], p[23], p[22], p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1]}&{c[44], c[43], c[42], c[41], c[40], c[39], c[38], c[37], c[36], c[35], c[34], c[33], c[32], c[31], c[30], c[29], c[28], c[27], c[26], c[25], c[24], c[23], c[22], c[21], c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0]});
assign sum_o={p[47], p[46], p[45], p[44], p[43], p[42], p[41], p[40], p[39], p[38], p[37], p[36], p[35], p[34], p[33], p[32], p[31], p[30], p[29], p[28], p[27], p[26], p[25], p[24], p[23], p[22], p[21], p[20], p[19], p[18], p[17], p[16], p[15], p[14], p[13], p[12], p[11], p[10], p[9], p[8], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[45], c[44], c[43], c[42], c[41], c[40], c[39], c[38], c[37], c[36], c[35], c[34], c[33], c[32], c[31], c[30], c[29], c[28], c[27], c[26], c[25], c[24], c[23], c[22], c[21], c[20], c[19], c[18], c[17], c[16], c[15], c[14], c[13], c[12], c[11], c[10], c[9], c[8], c[7], c[6], c[5], c[4], c[3], c[2], c[1], c[0], g[0], 1'b0};
endmodule

module sigmoid_adder_w8_a0_b0_c1(input wire[7:0] a_i,input wire[7:0] b_i,output wire[7:0] sum_o);
wire[7:0] p;
assign p={a_i[7], a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} ^ {b_i[7], b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[6:0] g;
assign g={a_i[6], a_i[5], a_i[4], a_i[3], a_i[2], a_i[1], a_i[0]} & {b_i[6], b_i[5], b_i[4], b_i[3], b_i[2], b_i[1], b_i[0]};
wire[6:0] c;
assign c[0] = g[0]|p[0];
assign {c[6], c[5], c[4], c[3], c[2], c[1]} = {g[6], g[5], g[4], g[3], g[2], g[1]}|({p[6], p[5], p[4], p[3], p[2], p[1]}&{c[5], c[4], c[3], c[2], c[1], c[0]});
assign sum_o={p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]} ^ {c[6], c[5], c[4], c[3], c[2], c[1], c[0], 1'b1};
endmodule
