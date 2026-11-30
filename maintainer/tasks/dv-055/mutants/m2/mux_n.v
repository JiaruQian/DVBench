`timescale 1ns / 1ps

module mux #
(
    parameter N = 16
)
(
    input       [N-1:0]     a1,
    input       [N-1:0]     a2,
    input       [N-1:0]     a3,
    input       [N-1:0]     a4,
    input       [N-1:0]     a5,
    input       [2:0]       sel,

    output reg  [N-1:0]     c
);

  always @ (*) begin
    case (sel)
      3'b000    :   c = a1;
      3'b001    :   c = a2;
      3'b010    :   c = a3;
      3'b011    :   c = a4;
      3'b100    :   c = a5;
      default   :   c = 0;
    endcase
  end // always

endmodule

// Static connection specializations; the original generic mux remains.
module mux_static_M_in1_i_mac1(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac1(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac2(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac2(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac3(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac3(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac4(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac4(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac5(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac5(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac6(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac6(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac7(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac7(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac8(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac8(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac9(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac9(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac10(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac10(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac11(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac11(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac12(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac12(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac13(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac13(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac14(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac14(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac15(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac15(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in1_i_mac16(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_in2_i_mac16(
  input [15:0] a2,
  input [15:0] a3,
  input [15:0] a4,
  input [15:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = a2;
      3'd2: c = a3;
      3'd3: c = a4;
      3'd4: c = a5;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac1(
  input [1:0] a1,
  input [1:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac1(
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = 16'b0;
      3'd2: c = 16'b0;
      3'd3: c = 16'b0;
      3'd4: c = 16'b0;
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac2(
  input [1:0] a1,
  input [0:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[1], a4[1], a4[0], a4[1], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[1], a5[1], a5[1], a5[0], a5[1], a5[1]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac2(
  input [1:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[1], a4[0], a4[0], a4[0], a4[1], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[0], a5[0], a5[0], a5[1]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac3(
  input [1:0] a1,
  input [1:0] a2,
  input [0:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[0], a4[1], a4[1], a4[0], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[1], a5[0], a5[1], a5[1], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac3(
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = 16'b0;
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[0], a4[1], a4[1], a4[0], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[0], a5[0], a5[0], a5[1], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac4(
  input [1:0] a1,
  input [0:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[1], a3[1], a3[1], a3[1], a3[1], a3[1], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0], a3[1], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[1], a4[0], a4[0], a4[0], a4[1], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[0], a5[1], a5[0], a5[1], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac4(
  input [1:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[1], a4[1], a4[0], a4[1], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[0], a5[0], a5[0], a5[1], a5[1], a5[1], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac5(
  input [1:0] a1,
  input [1:0] a2,
  input [1:0] a3,
  input [0:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[0], a5[1], a5[1], a5[0], a5[1], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac5(
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = 16'b0;
      3'd2: c = 16'b0;
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[0], a5[1], a5[1], a5[0], a5[1], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac6(
  input [1:0] a1,
  input [0:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[0], a4[0], a4[1], a4[1], a4[1], a4[1], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[0], a5[0], a5[0], a5[1], a5[1], a5[1], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac6(
  input [1:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[1], a4[1], a4[0], a4[1], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[0], a5[1], a5[0], a5[1], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac7(
  input [1:0] a1,
  input [1:0] a2,
  input [0:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0]};
      3'd3: c = {a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[0], a4[1], a4[0], a4[0], a4[1], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[0], a5[0], a5[0], a5[1], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac7(
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = 16'b0;
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[0], a4[1], a4[1], a4[0], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[1], a5[0], a5[1], a5[1], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac8(
  input [1:0] a1,
  input [0:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[1], a3[1], a3[1], a3[1], a3[1], a3[1], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0], a3[1], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[0], a4[0], a4[0], a4[1], a4[0], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[0], a5[0], a5[0], a5[1]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac8(
  input [1:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[1], a4[0], a4[0], a4[0], a4[1], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[1], a5[1], a5[1], a5[0], a5[1], a5[1]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac9(
  input [1:0] a1,
  input [1:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [0:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac9(
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = 16'b0;
      3'd2: c = 16'b0;
      3'd3: c = 16'b0;
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac10(
  input [1:0] a1,
  input [0:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[1], a4[1], a4[0], a4[1], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[0], a5[0], a5[1], a5[1], a5[1], a5[1]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac10(
  input [1:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[1], a4[0], a4[0], a4[0], a4[1], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[1], a5[1], a5[1], a5[0], a5[1], a5[1]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac11(
  input [1:0] a1,
  input [1:0] a2,
  input [0:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[0], a4[1], a4[1], a4[0], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[0], a5[0], a5[1], a5[1], a5[1], a5[1], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac11(
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = 16'b0;
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[0], a4[1], a4[1], a4[0], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[1], a5[0], a5[1], a5[1], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac12(
  input [1:0] a1,
  input [0:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[1], a3[1], a3[1], a3[1], a3[1], a3[1], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0], a3[1], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[1], a4[0], a4[0], a4[0], a4[1], a4[0]};
      3'd4: c = {a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[0], a5[1], a5[1], a5[1], a5[0], a5[0], a5[1], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac12(
  input [1:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[1], a4[1], a4[0], a4[1], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[0], a5[1], a5[0], a5[1], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac13(
  input [1:0] a1,
  input [1:0] a2,
  input [1:0] a3,
  input [0:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0]};
      3'd4: c = {a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[0], a5[1], a5[0], a5[0], a5[1], a5[1], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac13(
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = 16'b0;
      3'd2: c = 16'b0;
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[0], a5[1], a5[1], a5[0], a5[1], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac14(
  input [1:0] a1,
  input [0:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[0], a4[0], a4[1], a4[1], a4[1], a4[1], a4[0]};
      3'd4: c = {a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[0], a5[0], a5[1], a5[0], a5[1], a5[1], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac14(
  input [1:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[1], a4[1], a4[0], a4[1], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[0], a5[0], a5[0], a5[1], a5[1], a5[1], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac15(
  input [1:0] a1,
  input [1:0] a2,
  input [0:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0]};
      3'd3: c = {a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[0], a4[1], a4[0], a4[0], a4[1], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[0], a5[0], a5[0], a5[1], a5[0], a5[1], a5[0], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac15(
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = 16'b0;
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[0], a4[1], a4[1], a4[0], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[0], a5[0], a5[0], a5[1], a5[0]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_r_mac16(
  input [1:0] a1,
  input [0:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = {a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[1], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0], a1[0]};
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[1], a3[1], a3[1], a3[1], a3[1], a3[1], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0], a3[1], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[1], a4[0], a4[0], a4[0], a4[1], a4[0], a4[1], a4[0], a4[0]};
      3'd4: c = {a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[1], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[0], a5[1]};
      default: c = 0;
    endcase
  end
endmodule

module mux_static_M_i_mac16(
  input [1:0] a2,
  input [1:0] a3,
  input [1:0] a4,
  input [1:0] a5,
  input [2:0] sel,
  output reg [15:0] c
);
  always @(*) begin
    case(sel)
      3'd0: c = 16'b0;
      3'd1: c = {a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[1], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0], a2[0]};
      3'd2: c = {a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[0], a3[1], a3[0], a3[1], a3[1], a3[0], a3[1], a3[0], a3[0]};
      3'd3: c = {a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[0], a4[1], a4[1], a4[0], a4[0], a4[0], a4[1], a4[0]};
      3'd4: c = {a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[0], a5[1], a5[1], a5[0], a5[0], a5[0], a5[1]};
      default: c = 0;
    endcase
  end
endmodule
