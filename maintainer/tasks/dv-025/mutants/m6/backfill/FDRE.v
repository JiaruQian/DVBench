///////////////////////////////////////////////////////////////////////////////
// Copyright (c) 1995/2014 Xilinx, Inc.
// All Right Reserved.
///////////////////////////////////////////////////////////////////////////////
//   ____  ____
//  /   /\/   /
// /___/  \  /    Vendor : Xilinx
// \   \   \/     Version : 2014.2
//  \   \         Description : Xilinx Unified Simulation Library Component
//  /   /                  D Flip-Flop with Clock Enable and Synchronous Reset
// /___/   /\     Filename : FDRE.v
// \   \  /  \
//  \___\/\___\
//
// Revision:
//    08/25/10 - Initial version.
//    10/20/10 - remove unused pin line from table.
//    12/08/11 - add MSGON and XON attributes (CR636891)
//    01/16/12 - 640813 - add MSGON and XON functionality
//    04/16/13 - PR683925 - add invertible pin support.
// End Revision

`timescale  1 ps / 1 ps

primitive sffsrce_fdre (q, ici, clk, d, ce, set, rst, srst, notifier);

  output q; reg q;
  input ici, clk, d, ce, set, rst, srst, notifier;

  table

//  ici  clk    d     ce   set   rst srst notifier   q     q+;

     ?    ?     ?     ?     1     0   ?      ?   :   ?  :  1;
     ?    ?     ?     ?     ?     1   ?      ?   :   ?  :  0;
     ?   (??)   ?     0     0     0   0      ?   :   ?  :  -;
     ?    ?    (??)   ?     ?     ?   ?      ?   :   ?  :  -;
     ?    ?     ?    (??)   ?     ?   ?      ?   :   ?  :  -;

     0   (01)   0     1     0     0   0      ?   :   ?  :  0;
     0   (01)   1     1     0     0   0      ?   :   ?  :  1;
     0   (01)   x     1     0     0   0      ?   :   ?  :  x;
     1   (10)   0     1     0     0   0      ?   :   ?  :  0;
     1   (10)   1     1     0     0   0      ?   :   ?  :  1;
     1   (10)   x     1     0     0   0      ?   :   ?  :  x;

     0   (01)   ?     ?     0     0   1      ?   :   ?  :  0;
     1   (10)   ?     ?     0     0   1      ?   :   ?  :  0;

     0   (01)   0     x     0     0   0      ?   :   0  :  0;
     0   (01)   1     x     0     0   0      ?   :   1  :  1;
     1   (10)   0     x     0     0   0      ?   :   0  :  0;
     1   (10)   1     x     0     0   0      ?   :   1  :  1;

     0   (x1)   ?     ?     0     0   1      ?   :   0  :  0;
     0   (x1)   ?     ?     0     0   1      ?   :   1  :  x;
     0   (0x)   ?     ?     0     0   1      ?   :   0  :  0;
     0   (0x)   ?     ?     0     0   1      ?   :   1  :  x;

     0   (1?)   ?     ?     0     0   ?      ?   :   ?  :  -;
     0   (?0)   ?     ?     0     0   ?      ?   :   ?  :  -;

     0   (01)   ?     0     0     0   x      ?   :   0  :  0;
     0   (01)   0     1     0     0   x      ?   :   ?  :  0;
//   0   (01)   ?     0     0     0   0      ?   :   1  :  1;
//   0   (01)   1     1     0     0   0      ?   :   ?  :  1;

     0   (?1)   ?     0     0     0   x      ?   :   0  :  0;
//   0   (?1)   ?     0     0     0   0      ?   :   1  :  1;
     0   (0?)   ?     0     0     0   x      ?   :   0  :  0;
//   0   (0?)   ?     0     0     0   0      ?   :   1  :  1;

     0   (01)   0     ?     0     x   0      ?   :   0  :  0;
     0   (01)   ?     0     0     x   x      ?   :   0  :  0;
     0   (01)   0     ?     0     x   x      ?   :   0  :  0;
     0   (01)   ?     ?     0     x   1      ?   :   ?  :  0;
     0   (01)   0     1     0     x   ?      ?   :   ?  :  0;

     0   (0?)   0     ?     0     x   0      ?   :   0  :  0;
     0   (0?)   ?     0     0     x   x      ?   :   0  :  0;
     0   (0?)   0     ?     0     x   x      ?   :   0  :  0;
     0   (0?)   ?     ?     0     x   1      ?   :   0  :  0;
     0   (?1)   0     ?     0     x   0      ?   :   0  :  0;
     0   (?1)   ?     0     0     x   x      ?   :   0  :  0;
     0   (?1)   0     ?     0     x   x      ?   :   0  :  0;
     0   (?1)   ?     ?     0     x   1      ?   :   0  :  0;

     0   (01)   1     ?     x     0   0      ?   :   1  :  1;
     0   (01)   ?     0     x     0   0      ?   :   1  :  1;
//   0   (01)   ?     ?     x     0   0      ?   :   ?  :  1;
     0   (01)   1     1     x     0   0      ?   :   ?  :  1;

     0   (0?)   1     ?     x     0   0      ?   :   1  :  1;
     0   (0?)   ?     0     x     0   0      ?   :   1  :  1;
//   0   (0?)   1     ?     x     0   0      ?   :   1  :  1;
//   0   (0?)   ?     ?     x     0   0      ?   :   1  :  1;
     0   (?1)   1     ?     x     0   0      ?   :   1  :  1;
     0   (?1)   ?     0     x     0   0      ?   :   1  :  1;
//   0   (?1)   1     ?     x     0   0      ?   :   1  :  1;
//   0   (?1)   ?     ?     x     0   0      ?   :   1  :  1;

     ?    ?     ?     ?     0    (?x) ?      ?   :   0  :  0;
     ?    ?     ?     ?    (?x)   0   ?      ?   :   1  :  1;

     0   (?1)   1     ?     ?     0   0      ?   :   1  :  1;
     0   (?1)   0     ?     0     ?   ?      ?   :   0  :  0;
     0   (0?)   1     ?     ?     0   0      ?   :   1  :  1;
     0   (0?)   0     ?     0     ?   ?      ?   :   0  :  0;

     1   (x0)   ?     ?     0     0   1      ?   :   0  :  0;
     1   (x0)   ?     ?     0     0   1      ?   :   1  :  x;
     1   (1x)   ?     ?     0     0   1      ?   :   0  :  0;
     1   (1x)   ?     ?     0     0   1      ?   :   1  :  x;

     1   (0?)   ?     ?     0     0   ?      ?   :   ?  :  -;
     1   (?1)   ?     ?     0     0   ?      ?   :   ?  :  -;

     1   (10)   ?     0     0     0   x      ?   :   0  :  0;
     1   (10)   0     1     0     0   x      ?   :   ?  :  0;
//   1   (10)   ?     0     0     0   0      ?   :   1  :  1;
//   1   (10)   1     1     0     0   0      ?   :   ?  :  1;

     1   (?0)   ?     0     0     0   x      ?   :   0  :  0;
//   1   (?0)   ?     0     0     0   0      ?   :   1  :  1;
     1   (1?)   ?     0     0     0   x      ?   :   0  :  0;
//   1   (1?)   ?     0     0     0   0      ?   :   1  :  1;

     1   (10)   0     ?     0     x   0      ?   :   0  :  0;
     1   (10)   ?     0     0     x   x      ?   :   0  :  0;
     1   (10)   0     ?     0     x   x      ?   :   0  :  0;
     1   (10)   ?     ?     0     x   1      ?   :   ?  :  0;
     1   (10)   0     1     0     x   ?      ?   :   ?  :  0;

     1   (1?)   0     ?     0     x   0      ?   :   0  :  0;
     1   (1?)   ?     0     0     x   x      ?   :   0  :  0;
     1   (1?)   0     ?     0     x   x      ?   :   0  :  0;
     1   (1?)   ?     ?     0     x   1      ?   :   0  :  0;
     1   (?0)   0     ?     0     x   0      ?   :   0  :  0;
     1   (?0)   ?     0     0     x   x      ?   :   0  :  0;
     1   (?0)   0     ?     0     x   x      ?   :   0  :  0;
     1   (?0)   ?     ?     0     x   1      ?   :   0  :  0;

     1   (10)   1     ?     x     0   0      ?   :   1  :  1;
     1   (10)   ?     0     x     0   0      ?   :   1  :  1;
//   1   (10)   1     ?     x     0   0      ?   :   1  :  1;
     1   (10)   1     1     x     0   0      ?   :   ?  :  1;

     1   (1?)   1     ?     x     0   0      ?   :   1  :  1;
     1   (1?)   ?     0     x     0   0      ?   :   1  :  1;
//   1   (1?)   1     ?     x     0   0      ?   :   1  :  1;
//   1   (1?)   ?     ?     x     0   0      ?   :   1  :  1;
     1   (?0)   1     ?     x     0   0      ?   :   1  :  1;
     1   (?0)   ?     0     x     0   0      ?   :   1  :  1;
//   1   (?0)   1     ?     x     0   0      ?   :   1  :  1;
//   1   (?0)   ?     ?     x     0   0      ?   :   1  :  1;

     1   (?0)   1     ?     ?     0   0      ?   :   1  :  1;
     1   (?0)   0     ?     0     ?   ?      ?   :   0  :  0;
     1   (1?)   1     ?     ?     0   0      ?   :   1  :  1;
     1   (1?)   0     ?     0     ?   ?      ?   :   0  :  0;

// either
     ?    ?     ?     ?    (?0)   ?   ?      ?   :   ?  :  -;
     ?    ?     ?     ?     x    (?0) ?      ?   :   ?  :  x;
     ?    ?     ?     ?     0    (?0) ?      ?   :   ?  :  -;
     ?    ?     ?     ?     ?     ?  (??)    ?   :   ?  :  -;

     ?    ?     ?     ?     ?     ?   ?      *   :   ?  :  x;

  endtable

endprimitive

`celldefine 
module FDRE #(
  `ifdef XIL_TIMING //Simprim 
  parameter LOC = "UNPLACED",
  parameter MSGON = "TRUE",
  parameter XON = "TRUE",
  `endif
  parameter [0:0] INIT = 1'b0,
  parameter [0:0] IS_C_INVERTED = 1'b0,
  parameter [0:0] IS_D_INVERTED = 1'b0,
  parameter [0:0] IS_R_INVERTED = 1'b0
)(
  output Q,
  
  input C,
  input D
);
  localparam CE = 1'b1;
  localparam R = 1'b0;


    wire o_out;
`ifdef XIL_TIMING
    wire D_dly, C_dly, CE_dly;
    wire R_dly;
`endif

    wire D_in;
    localparam CE_in = 1'b1;
    localparam R_in = ^{1'b0, IS_R_INVERTED};
    localparam [0:0] IS_C_INVERTED_BIN = IS_C_INVERTED;
    localparam [0:0] IS_D_INVERTED_BIN = IS_D_INVERTED;
    localparam [0:0] IS_R_INVERTED_BIN = IS_R_INVERTED;
    
    reg q_out = INIT;
    reg notifier;
    wire notifier1;
    reg rst_int, set_int;

`ifdef XIL_TIMING
    wire ngsr, in_out;
    wire nrst;
    wire in_clk_enable, in_clk_enable_p, in_clk_enable_n;
    wire ce_clk_enable, ce_clk_enable_p, ce_clk_enable_n;
    reg init_enable = 1'b1;
    wire rst_clk_enable, rst_clk_enable_p, rst_clk_enable_n;
`endif

    tri0 glblGSR = glbl.GSR;

    assign Q = q_out;

`ifdef XIL_TIMING
    not (ngsr, glblGSR);
    xor (in_out, D_in, Q);
    not (nrst, R_in);

    and (in_clk_enable, ngsr, nrst, CE_in);
    and (ce_clk_enable, ngsr, nrst, in_out);
    and (rst_clk_enable, ngsr, CE_in, D_in);
    always @(negedge nrst) init_enable = (MSGON =="TRUE") && ~glblGSR && (Q ^ INIT);

    assign notifier1 = (XON == "FALSE") ?  1'bx : notifier;
    assign ce_clk_enable_n = (MSGON =="TRUE") && ce_clk_enable && (IS_C_INVERTED == 1'b1);
    assign in_clk_enable_n = (MSGON =="TRUE") && in_clk_enable && (IS_C_INVERTED == 1'b1);
    assign rst_clk_enable_n = (MSGON =="TRUE") && rst_clk_enable && (IS_C_INVERTED == 1'b1);
    assign ce_clk_enable_p = (MSGON =="TRUE") && ce_clk_enable && (IS_C_INVERTED == 1'b0);
    assign in_clk_enable_p = (MSGON =="TRUE") && in_clk_enable && (IS_C_INVERTED == 1'b0);
    assign rst_clk_enable_p = (MSGON =="TRUE") && rst_clk_enable && (IS_C_INVERTED == 1'b0);
`else
    assign notifier1 = 1'bx;
`endif

    generate if (INIT === 1'b0) begin : init_zero
    always @(glblGSR)
      if (glblGSR) begin set_int = 1'b0; rst_int = 1'b1; end
      else begin set_int = 1'b0; rst_int = 1'b0; end
    end else begin : other_init
    always @(glblGSR)
      if (glblGSR) 
        if (INIT) begin
          set_int = 1'b1;
          rst_int = 1'b0;
        end
        else begin
          set_int = 1'b0;
          rst_int = 1'b1;
        end
      else begin
        set_int = 1'b0;
        rst_int = 1'b0;
      end

    end endgenerate

`ifdef XIL_TIMING
    sffsrce_fdre (o_out, IS_C_INVERTED_BIN, C_dly, D_in, CE_in, set_int, rst_int, R_in, notifier1);
`else
    sffsrce_fdre (o_out, IS_C_INVERTED_BIN, C, D_in, CE_in, set_int, rst_int, R_in, notifier1);
`endif

    always @(o_out) q_out = o_out;

    
    
    
`ifdef XIL_TIMING
    
    assign D_in = ^{D_dly, IS_D_INVERTED_BIN};
    
`else
    
    assign D_in = ^{D, IS_D_INVERTED_BIN};
    
`endif

  specify
  (C => Q) = (100:100:100, 100:100:100);
`ifdef XIL_TIMING
  $setuphold (negedge C, negedge D, 0:0:0, 0:0:0, notifier,in_clk_enable_n,in_clk_enable_n,C_dly,D_dly);
  $setuphold (negedge C, posedge D, 0:0:0, 0:0:0, notifier,in_clk_enable_n,in_clk_enable_n,C_dly,D_dly);
  $setuphold (posedge C, negedge D, 0:0:0, 0:0:0, notifier,in_clk_enable_p,in_clk_enable_p,C_dly,D_dly);
  $setuphold (posedge C, posedge D, 0:0:0, 0:0:0, notifier,in_clk_enable_p,in_clk_enable_p,C_dly,D_dly);
`endif
  specparam PATHPULSE$ = 0;
  endspecify
endmodule

`endcelldefine
