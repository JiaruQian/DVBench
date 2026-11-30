// Copyright (c) 2018 - 2019 ETH Zurich, University of Bologna
// All rights reserved.
//
// This code is under development and not yet released to the public.
// Until it is released, the code is under the copyright of ETH Zurich and
// the University of Bologna, and may contain confidential and/or unpublished
// work. Any reuse/redistribution is strictly forbidden without written
// permission from ETH Zurich.
//
// Bug fixes and contributions will eventually be released under the
// SolderPad open hardware license in the context of the PULP platform
// (http://www.pulp-platform.org), under the copyright of ETH Zurich and the
// University of Bologna.

/// A trailing zero counter / leading zero counter.
/// Set MODE to 0 for trailing zero counter => cnt_o is the number of trailing zeros (from the LSB)
/// Set MODE to 1 for leading zero counter  => cnt_o is the number of leading zeros  (from the MSB)
/// If the input does not contain a zero, `empty_o` is asserted. Additionally `cnt_o` contains
/// the maximum number of zeros - 1. For example:
///   in_i = 000_0000, empty_o = 1, cnt_o = 6 (mode = 0)
///   in_i = 000_0001, empty_o = 0, cnt_o = 0 (mode = 0)
///   in_i = 000_1000, empty_o = 0, cnt_o = 3 (mode = 0)
/// Furthermore, this unit contains a more efficient implementation for Verilator (simulation only).
/// This speeds up simulation significantly.
module lzc #(
  /// The width of the input vector.
  parameter int unsigned WIDTH = 2,
  /// Mode selection: 0 -> trailing zero, 1 -> leading zero
  parameter bit          MODE  = 1'b0,
  /// Dependent parameter. Do **not** change!
  ///
  /// Width of the output signal with the zero count.
  parameter int unsigned CNT_WIDTH = cf_math_pkg::idx_width(WIDTH)
) (
  /// Input vector to be counted.
  input  logic [WIDTH-1:0]     in_i,
  /// Count of the leading / trailing zeros.
  output logic [CNT_WIDTH-1:0] cnt_o,
  /// Counter is empty: Asserted if all bits in in_i are zero.
  output logic                 empty_o
);

  if (WIDTH == 1) begin : gen_degenerate_lzc

    assign cnt_o[0] = !in_i[0];
    assign empty_o = !in_i[0];

  end else begin : gen_lzc

    localparam int unsigned NumLevels = $clog2(WIDTH);

    // pragma translate_off
    initial begin
      assert(WIDTH > 0) else $fatal(1, "input must be at least one bit wide");
    end
    // pragma translate_on

    if (WIDTH == 51 && CNT_WIDTH == 6) begin : gen_static_indices
    logic [WIDTH-1:0] in_tmp;
    always_comb begin : flip_vector
      for (int unsigned i = 0; i < WIDTH; i++) begin
        in_tmp[i] = (MODE) ? in_i[WIDTH-1-i] : in_i[i];
      end
    end
    if (1) begin : n62
      localparam logic sel = 1'b0;
      localparam logic i0 = 1'b0;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n61
      localparam logic sel = 1'b0;
      localparam logic i0 = 1'b0;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n60
      localparam logic sel = 1'b0;
      localparam logic i0 = 1'b0;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n59
      localparam logic sel = 1'b0;
      localparam logic i0 = 1'b0;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n58
      localparam logic sel = 1'b0;
      localparam logic i0 = 1'b0;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n57
      localparam logic sel = 1'b0;
      localparam logic i0 = 1'b0;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n56
      wire sel; assign sel = in_tmp[50];
      localparam logic i0 = 1'b0;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n55
      wire sel; assign sel = in_tmp[48] | in_tmp[49];
      wire i0; assign i0 = (in_tmp[48] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n54
      wire sel; assign sel = in_tmp[46] | in_tmp[47];
      wire i0; assign i0 = (in_tmp[46] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n53
      wire sel; assign sel = in_tmp[44] | in_tmp[45];
      wire i0; assign i0 = (in_tmp[44] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n52
      wire sel; assign sel = in_tmp[42] | in_tmp[43];
      wire i0; assign i0 = (in_tmp[42] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n51
      wire sel; assign sel = in_tmp[40] | in_tmp[41];
      wire i0; assign i0 = (in_tmp[40] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n50
      wire sel; assign sel = in_tmp[38] | in_tmp[39];
      wire i0; assign i0 = (in_tmp[38] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n49
      wire sel; assign sel = in_tmp[36] | in_tmp[37];
      wire i0; assign i0 = (in_tmp[36] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n48
      wire sel; assign sel = in_tmp[34] | in_tmp[35];
      wire i0; assign i0 = (in_tmp[34] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n47
      wire sel; assign sel = in_tmp[32] | in_tmp[33];
      wire i0; assign i0 = (in_tmp[32] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n46
      wire sel; assign sel = in_tmp[30] | in_tmp[31];
      wire i0; assign i0 = (in_tmp[30] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n45
      wire sel; assign sel = in_tmp[28] | in_tmp[29];
      wire i0; assign i0 = (in_tmp[28] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n44
      wire sel; assign sel = in_tmp[26] | in_tmp[27];
      wire i0; assign i0 = (in_tmp[26] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n43
      wire sel; assign sel = in_tmp[24] | in_tmp[25];
      wire i0; assign i0 = (in_tmp[24] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n42
      wire sel; assign sel = in_tmp[22] | in_tmp[23];
      wire i0; assign i0 = (in_tmp[22] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n41
      wire sel; assign sel = in_tmp[20] | in_tmp[21];
      wire i0; assign i0 = (in_tmp[20] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n40
      wire sel; assign sel = in_tmp[18] | in_tmp[19];
      wire i0; assign i0 = (in_tmp[18] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n39
      wire sel; assign sel = in_tmp[16] | in_tmp[17];
      wire i0; assign i0 = (in_tmp[16] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n38
      wire sel; assign sel = in_tmp[14] | in_tmp[15];
      wire i0; assign i0 = (in_tmp[14] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n37
      wire sel; assign sel = in_tmp[12] | in_tmp[13];
      wire i0; assign i0 = (in_tmp[12] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n36
      wire sel; assign sel = in_tmp[10] | in_tmp[11];
      wire i0; assign i0 = (in_tmp[10] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n35
      wire sel; assign sel = in_tmp[8] | in_tmp[9];
      wire i0; assign i0 = (in_tmp[8] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n34
      wire sel; assign sel = in_tmp[6] | in_tmp[7];
      wire i0; assign i0 = (in_tmp[6] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n33
      wire sel; assign sel = in_tmp[4] | in_tmp[5];
      wire i0; assign i0 = (in_tmp[4] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n32
      wire sel; assign sel = in_tmp[2] | in_tmp[3];
      wire i0; assign i0 = (in_tmp[2] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n31
      wire sel; assign sel = in_tmp[0] | in_tmp[1];
      wire i0; assign i0 = (in_tmp[0] == 1'b1) ? 1'b0 : 1'b1;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n30
      wire sel; assign sel = n61.sel | n62.sel;
      localparam logic i0 = 1'b0;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n29
      wire sel; assign sel = n59.sel | n60.sel;
      localparam logic i0 = 1'b0;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n28
      wire sel; assign sel = n57.sel | n58.sel;
      localparam logic i0 = 1'b0;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n27
      wire sel; assign sel = n55.sel | n56.sel;
      wire i0; assign i0 = (n55.sel == 1'b1) ? n55.i0 : n56.i0;
      wire i1; assign i1 = (n55.sel == 1'b1) ? n55.i1 : n56.i1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n26
      wire sel; assign sel = n53.sel | n54.sel;
      wire i0; assign i0 = (n53.sel == 1'b1) ? n53.i0 : n54.i0;
      wire i1; assign i1 = (n53.sel == 1'b1) ? n53.i1 : n54.i1;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n25
      wire sel; assign sel = n51.sel | n52.sel;
      wire i0; assign i0 = (n51.sel == 1'b1) ? n51.i0 : n52.i0;
      wire i1; assign i1 = (n51.sel == 1'b1) ? n51.i1 : n52.i1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n24
      wire sel; assign sel = n49.sel | n50.sel;
      wire i0; assign i0 = (n49.sel == 1'b1) ? n49.i0 : n50.i0;
      wire i1; assign i1 = (n49.sel == 1'b1) ? n49.i1 : n50.i1;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n23
      wire sel; assign sel = n47.sel | n48.sel;
      wire i0; assign i0 = (n47.sel == 1'b1) ? n47.i0 : n48.i0;
      wire i1; assign i1 = (n47.sel == 1'b1) ? n47.i1 : n48.i1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n22
      wire sel; assign sel = n45.sel | n46.sel;
      wire i0; assign i0 = (n45.sel == 1'b1) ? n45.i0 : n46.i0;
      wire i1; assign i1 = (n45.sel == 1'b1) ? n45.i1 : n46.i1;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n21
      wire sel; assign sel = n43.sel | n44.sel;
      wire i0; assign i0 = (n43.sel == 1'b1) ? n43.i0 : n44.i0;
      wire i1; assign i1 = (n43.sel == 1'b1) ? n43.i1 : n44.i1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n20
      wire sel; assign sel = n41.sel | n42.sel;
      wire i0; assign i0 = (n41.sel == 1'b1) ? n41.i0 : n42.i0;
      wire i1; assign i1 = (n41.sel == 1'b1) ? n41.i1 : n42.i1;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n19
      wire sel; assign sel = n39.sel | n40.sel;
      wire i0; assign i0 = (n39.sel == 1'b1) ? n39.i0 : n40.i0;
      wire i1; assign i1 = (n39.sel == 1'b1) ? n39.i1 : n40.i1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n18
      wire sel; assign sel = n37.sel | n38.sel;
      wire i0; assign i0 = (n37.sel == 1'b1) ? n37.i0 : n38.i0;
      wire i1; assign i1 = (n37.sel == 1'b1) ? n37.i1 : n38.i1;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n17
      wire sel; assign sel = n35.sel | n36.sel;
      wire i0; assign i0 = (n35.sel == 1'b1) ? n35.i0 : n36.i0;
      wire i1; assign i1 = (n35.sel == 1'b1) ? n35.i1 : n36.i1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n16
      wire sel; assign sel = n33.sel | n34.sel;
      wire i0; assign i0 = (n33.sel == 1'b1) ? n33.i0 : n34.i0;
      wire i1; assign i1 = (n33.sel == 1'b1) ? n33.i1 : n34.i1;
      localparam logic i2 = 1'b1;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n15
      wire sel; assign sel = n31.sel | n32.sel;
      wire i0; assign i0 = (n31.sel == 1'b1) ? n31.i0 : n32.i0;
      wire i1; assign i1 = (n31.sel == 1'b1) ? n31.i1 : n32.i1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n14
      wire sel; assign sel = n29.sel | n30.sel;
      localparam logic i0 = 1'b0;
      localparam logic i1 = 1'b0;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n13
      wire sel; assign sel = n27.sel | n28.sel;
      wire i0; assign i0 = (n27.sel == 1'b1) ? n27.i0 : n28.i0;
      wire i1; assign i1 = (n27.sel == 1'b1) ? n27.i1 : n28.i1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      wire i4; assign i4 = (n27.sel == 1'b1) ? n27.i4 : n28.i4;
      wire i5; assign i5 = (n27.sel == 1'b1) ? n27.i5 : n28.i5;
    end
    if (1) begin : n12
      wire sel; assign sel = n25.sel | n26.sel;
      wire i0; assign i0 = (n25.sel == 1'b1) ? n25.i0 : n26.i0;
      wire i1; assign i1 = (n25.sel == 1'b1) ? n25.i1 : n26.i1;
      wire i2; assign i2 = (n25.sel == 1'b1) ? n25.i2 : n26.i2;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n11
      wire sel; assign sel = n23.sel | n24.sel;
      wire i0; assign i0 = (n23.sel == 1'b1) ? n23.i0 : n24.i0;
      wire i1; assign i1 = (n23.sel == 1'b1) ? n23.i1 : n24.i1;
      wire i2; assign i2 = (n23.sel == 1'b1) ? n23.i2 : n24.i2;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n10
      wire sel; assign sel = n21.sel | n22.sel;
      wire i0; assign i0 = (n21.sel == 1'b1) ? n21.i0 : n22.i0;
      wire i1; assign i1 = (n21.sel == 1'b1) ? n21.i1 : n22.i1;
      wire i2; assign i2 = (n21.sel == 1'b1) ? n21.i2 : n22.i2;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n9
      wire sel; assign sel = n19.sel | n20.sel;
      wire i0; assign i0 = (n19.sel == 1'b1) ? n19.i0 : n20.i0;
      wire i1; assign i1 = (n19.sel == 1'b1) ? n19.i1 : n20.i1;
      wire i2; assign i2 = (n19.sel == 1'b1) ? n19.i2 : n20.i2;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n8
      wire sel; assign sel = n17.sel | n18.sel;
      wire i0; assign i0 = (n17.sel == 1'b1) ? n17.i0 : n18.i0;
      wire i1; assign i1 = (n17.sel == 1'b1) ? n17.i1 : n18.i1;
      wire i2; assign i2 = (n17.sel == 1'b1) ? n17.i2 : n18.i2;
      localparam logic i3 = 1'b1;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n7
      wire sel; assign sel = n15.sel | n16.sel;
      wire i0; assign i0 = (n15.sel == 1'b1) ? n15.i0 : n16.i0;
      wire i1; assign i1 = (n15.sel == 1'b1) ? n15.i1 : n16.i1;
      wire i2; assign i2 = (n15.sel == 1'b1) ? n15.i2 : n16.i2;
      localparam logic i3 = 1'b0;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n6
      wire sel; assign sel = n13.sel | n14.sel;
      wire i0; assign i0 = (n13.sel == 1'b1) ? n13.i0 : n14.i0;
      wire i1; assign i1 = (n13.sel == 1'b1) ? n13.i1 : n14.i1;
      localparam logic i2 = 1'b0;
      localparam logic i3 = 1'b0;
      wire i4; assign i4 = (n13.sel == 1'b1) ? n13.i4 : n14.i4;
      wire i5; assign i5 = (n13.sel == 1'b1) ? n13.i5 : n14.i5;
    end
    if (1) begin : n5
      wire sel; assign sel = n11.sel | n12.sel;
      wire i0; assign i0 = (n11.sel == 1'b1) ? n11.i0 : n12.i0;
      wire i1; assign i1 = (n11.sel == 1'b1) ? n11.i1 : n12.i1;
      wire i2; assign i2 = (n11.sel == 1'b1) ? n11.i2 : n12.i2;
      wire i3; assign i3 = (n11.sel == 1'b1) ? n11.i3 : n12.i3;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b1;
    end
    if (1) begin : n4
      wire sel; assign sel = n9.sel | n10.sel;
      wire i0; assign i0 = (n9.sel == 1'b1) ? n9.i0 : n10.i0;
      wire i1; assign i1 = (n9.sel == 1'b1) ? n9.i1 : n10.i1;
      wire i2; assign i2 = (n9.sel == 1'b1) ? n9.i2 : n10.i2;
      wire i3; assign i3 = (n9.sel == 1'b1) ? n9.i3 : n10.i3;
      localparam logic i4 = 1'b1;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n3
      wire sel; assign sel = n7.sel | n8.sel;
      wire i0; assign i0 = (n7.sel == 1'b1) ? n7.i0 : n8.i0;
      wire i1; assign i1 = (n7.sel == 1'b1) ? n7.i1 : n8.i1;
      wire i2; assign i2 = (n7.sel == 1'b1) ? n7.i2 : n8.i2;
      wire i3; assign i3 = (n7.sel == 1'b1) ? n7.i3 : n8.i3;
      localparam logic i4 = 1'b0;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n2
      wire sel; assign sel = n5.sel | n6.sel;
      wire i0; assign i0 = (n5.sel == 1'b1) ? n5.i0 : n6.i0;
      wire i1; assign i1 = (n5.sel == 1'b1) ? n5.i1 : n6.i1;
      wire i2; assign i2 = (n5.sel == 1'b1) ? n5.i2 : n6.i2;
      wire i3; assign i3 = (n5.sel == 1'b1) ? n5.i3 : n6.i3;
      wire i4; assign i4 = (n5.sel == 1'b1) ? n5.i4 : n6.i4;
      wire i5; assign i5 = (n5.sel == 1'b1) ? n5.i5 : n6.i5;
    end
    if (1) begin : n1
      wire sel; assign sel = n3.sel | n4.sel;
      wire i0; assign i0 = (n3.sel == 1'b1) ? n3.i0 : n4.i0;
      wire i1; assign i1 = (n3.sel == 1'b1) ? n3.i1 : n4.i1;
      wire i2; assign i2 = (n3.sel == 1'b1) ? n3.i2 : n4.i2;
      wire i3; assign i3 = (n3.sel == 1'b1) ? n3.i3 : n4.i3;
      wire i4; assign i4 = (n3.sel == 1'b1) ? n3.i4 : n4.i4;
      localparam logic i5 = 1'b0;
    end
    if (1) begin : n0
      wire sel; assign sel = n1.sel | n2.sel;
      wire i0; assign i0 = (n1.sel == 1'b1) ? n1.i0 : n2.i0;
      wire i1; assign i1 = (n1.sel == 1'b1) ? n1.i1 : n2.i1;
      wire i2; assign i2 = (n1.sel == 1'b1) ? n1.i2 : n2.i2;
      wire i3; assign i3 = (n1.sel == 1'b1) ? n1.i3 : n2.i3;
      wire i4; assign i4 = (n1.sel == 1'b1) ? n1.i4 : n2.i4;
      wire i5; assign i5 = (n1.sel == 1'b1) ? n1.i5 : n2.i5;
    end
    assign cnt_o = {n0.i5,n0.i4,n0.i3,n0.i2,n0.i1,n0.i0};
    assign empty_o = ~n0.sel;
    end else begin : gen_generic_indices
    logic [WIDTH-1:0][NumLevels-1:0] index_lut;
    logic [2**NumLevels-1:0] sel_nodes;
    logic [2**NumLevels-1:0][NumLevels-1:0] index_nodes;

    logic [WIDTH-1:0] in_tmp;

    // reverse vector if required
    always_comb begin : flip_vector
      for (int unsigned i = 0; i < WIDTH; i++) begin
        in_tmp[i] = (MODE) ? in_i[WIDTH-1-i] : in_i[i];
      end
    end

    for (genvar j = 0; unsigned'(j) < WIDTH; j++) begin : g_index_lut
      assign index_lut[j] = (NumLevels)'(unsigned'(j));
    end

    for (genvar level = 0; unsigned'(level) < NumLevels; level++) begin : g_levels
      if (unsigned'(level) == NumLevels - 1) begin : g_last_level
        for (genvar k = 0; k < 2 ** level; k++) begin : g_level
          // if two successive indices are still in the vector...
          if (unsigned'(k) * 2 < WIDTH - 1) begin : g_reduce
            assign sel_nodes[2 ** level - 1 + k] = in_tmp[k * 2] | in_tmp[k * 2 + 1];
            assign index_nodes[2 ** level - 1 + k] = (in_tmp[k * 2] == 1'b1)
              ? index_lut[k * 2] :
                index_lut[k * 2 + 1];
          end
          // if only the first index is still in the vector...
          if (unsigned'(k) * 2 == WIDTH - 1) begin : g_base
            assign sel_nodes[2 ** level - 1 + k] = in_tmp[k * 2];
            assign index_nodes[2 ** level - 1 + k] = index_lut[k * 2];
          end
          // if index is out of range
          if (unsigned'(k) * 2 > WIDTH - 1) begin : g_out_of_range
            assign sel_nodes[2 ** level - 1 + k] = 1'b0;
            assign index_nodes[2 ** level - 1 + k] = '0;
          end
        end
      end else begin : g_not_last_level
        for (genvar l = 0; l < 2 ** level; l++) begin : g_level
          assign sel_nodes[2 ** level - 1 + l] =
              sel_nodes[2 ** (level + 1) - 1 + l * 2] | sel_nodes[2 ** (level + 1) - 1 + l * 2 + 1];
          assign index_nodes[2 ** level - 1 + l] = (sel_nodes[2 ** (level + 1) - 1 + l * 2] == 1'b1)
            ? index_nodes[2 ** (level + 1) - 1 + l * 2] :
              index_nodes[2 ** (level + 1) - 1 + l * 2 + 1];
        end
      end
    end

    assign cnt_o = NumLevels > unsigned'(0) ? index_nodes[0] : {($clog2(WIDTH)) {1'b0}};
    assign empty_o = NumLevels > unsigned'(0) ? ~sel_nodes[0] : ~(|in_i);

    end

  end : gen_lzc

endmodule : lzc
