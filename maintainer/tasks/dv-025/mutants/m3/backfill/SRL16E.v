///////////////////////////////////////////////////////////////////////////////
// Copyright (c) 1995/2016 Xilinx, Inc.
// All Right Reserved.
///////////////////////////////////////////////////////////////////////////////
//   ____  ____
//  /   /\/   /
// /___/  \  /    Vendor      : Xilinx
// \   \   \/     Version     : 2016.4
//  \   \         Description : Xilinx Unified Simulation Library Component
//  /   /                  16-Bit Shift Register Look-Up-Table with Clock Enable
// /___/   /\     Filename    : SRL16E.v
// \   \  /  \
//  \___\/\___\
//
///////////////////////////////////////////////////////////////////////////////
// Revision
//    03/23/04 - Initial version.
//    03/11/05 - Add LOC paramter;
//    05/07/08 - 468872 - Add negative setup/hold support
//    12/13/11 - 524859 - Added `celldefine and `endcelldefine
//    04/16/13 - 683925 - add invertible pin support.
// End Revision
///////////////////////////////////////////////////////////////////////////////

`timescale 1 ps/1 ps

`celldefine

module SRL16E #(
  `ifdef XIL_TIMING
  parameter LOC = "UNPLACED",
  `endif
  parameter [15:0] INIT = 16'h0000,
  parameter [0:0] IS_CLK_INVERTED = 1'b0
)(
  output reg Q,
  
  input CLK,
  input D
);
  localparam A0 = 1'b0;
  localparam A1 = 1'b1;
  localparam A2 = 1'b0;
  localparam A3 = 1'b0;
  localparam CE = 1'b1;


`ifdef XIL_TIMING
  wire CE_dly;
  wire CLK_dly;
  wire D_dly;
`endif

  reg [2:0] data = INIT[2:0];
  reg first_time = 1'b1;

  initial
  begin
    assign  data = INIT[2:0];
    assign  Q = INIT[{A3, A2, A1, A0}];
    first_time <= #100000 1'b0;
`ifdef XIL_TIMING
    while ((((CLK_dly !== 1'b0) && (IS_CLK_INVERTED == 1'b0)) ||
            ((CLK_dly !== 1'b1) && (IS_CLK_INVERTED == 1'b1))) &&
           (first_time == 1'b1)) #1000;
`else
    if (IS_CLK_INVERTED === 1'b0) begin
      while (CLK !== 1'b0) #1000;
    end else begin
    while ((((CLK !== 1'b0) && (IS_CLK_INVERTED == 1'b0)) ||
            ((CLK !== 1'b1) && (IS_CLK_INVERTED == 1'b1))) &&
           (first_time == 1'b1)) #1000;
    end
`endif
    deassign data;
    deassign  Q;
  end

generate if (IS_CLK_INVERTED !== 1'b0) begin : active_negative_polarity
`ifdef XIL_TIMING
  always @(negedge (CLK_dly && IS_CLK_INVERTED)) begin
    if (CE_dly == 1'b1) begin
      data[2:0] <= #100 {data[1:0], D_dly};
    end
  end
`else
  always @(negedge (CLK && IS_CLK_INVERTED)) begin
    begin
      data[2:0] <= #100 {data[1:0], D};
    end
  end
`endif
end endgenerate
`ifdef XIL_TIMING
  always @(posedge (CLK_dly && ~IS_CLK_INVERTED)) begin
    if (CE_dly == 1'b1) begin
      data[2:0] <= #100 {data[1:0], D_dly};
    end
  end
`else
  always @(posedge (CLK && ~IS_CLK_INVERTED)) begin
    begin
      data[2:0] <= #100 {data[1:0], D};
    end
  end
`endif

  always @ (data or A3 or A2 or A1 or A0) begin
    Q = data[{A3, A2, A1, A0}]; //    Q = data[A_in];
  end

`ifdef XIL_TIMING

  reg notifier;

  wire sh_clk_en_p;
  wire sh_clk_en_n;
  wire sh_ce_clk_en_p;
  wire sh_ce_clk_en_n;

  always @(notifier) 
    data[0] = 1'bx;

  assign sh_clk_en_p = ~IS_CLK_INVERTED;
  assign sh_clk_en_n = IS_CLK_INVERTED;
  assign sh_ce_clk_en_p = CE && ~IS_CLK_INVERTED;
  assign sh_ce_clk_en_n = CE && IS_CLK_INVERTED;

  specify
    (CLK => Q) = (0:0:0, 0:0:0);
    $period (negedge CLK, 0:0:0, notifier);
    $period (posedge CLK, 0:0:0, notifier);
    $setuphold (negedge CLK, negedge D, 0:0:0, 0:0:0, notifier,sh_ce_clk_en_n,sh_ce_clk_en_n,CLK_dly,D_dly);
    $setuphold (negedge CLK, posedge D, 0:0:0, 0:0:0, notifier,sh_ce_clk_en_n,sh_ce_clk_en_n,CLK_dly,D_dly);
    $setuphold (posedge CLK, negedge D, 0:0:0, 0:0:0, notifier,sh_ce_clk_en_p,sh_ce_clk_en_p,CLK_dly,D_dly);
    $setuphold (posedge CLK, posedge D, 0:0:0, 0:0:0, notifier,sh_ce_clk_en_p,sh_ce_clk_en_p,CLK_dly,D_dly);
    $width (negedge CLK, 0:0:0, 0, notifier);
    $width (posedge CLK, 0:0:0, 0, notifier);
    specparam PATHPULSE$ = 0;
  endspecify
`endif

endmodule

`endcelldefine
