// Standard header to adapt well known macros for prints and assertions.

// Users can define 'ASSERT_VERBOSE_COND' to add an extra gate to assert error printing.
`ifndef ASSERT_VERBOSE_COND_
  `ifdef ASSERT_VERBOSE_COND
    `define ASSERT_VERBOSE_COND_ (`ASSERT_VERBOSE_COND)
  `else  // ASSERT_VERBOSE_COND
    `define ASSERT_VERBOSE_COND_ 1
    `define REPAIR85_DEFAULT_ASSERT_VERBOSE
  `endif // ASSERT_VERBOSE_COND
`endif // not def ASSERT_VERBOSE_COND_

// Users can define 'STOP_COND' to add an extra gate to stop conditions.
`ifndef STOP_COND_
  `ifdef STOP_COND
    `define STOP_COND_ (`STOP_COND)
  `else  // STOP_COND
    `define STOP_COND_ 1
    `define REPAIR85_DEFAULT_STOP
  `endif // STOP_COND
`endif // not def STOP_COND_

module TLMonitor_5(
  input        clock,
               reset,
               io_in_a_ready,
               io_in_a_valid,
  input [2:0]  io_in_a_bits_opcode,
               io_in_a_bits_param,
               io_in_a_bits_size,
  input [5:0]  io_in_a_bits_source,
  input [12:0] io_in_a_bits_address,
  input [7:0]  io_in_a_bits_mask,
  input        io_in_a_bits_corrupt,
               io_in_d_ready,
               io_in_d_valid,
  input [2:0]  io_in_d_bits_opcode,
  input [1:0]  io_in_d_bits_param,
  input [2:0]  io_in_d_bits_size,
  input [5:0]  io_in_d_bits_source,
  input        io_in_d_bits_sink,
               io_in_d_bits_denied,
               io_in_d_bits_corrupt
);

  reg repair85_initial_zero;
  reg repair85_d_zero;
  function automatic [26:0] repair85_pack_flight(input logic [47:0] value);
    repair85_pack_flight = {value[47],value[46],value[45],value[44],value[43],value[42],value[41],value[40],value[39],value[38],value[37],value[36],value[35],value[34],value[33],value[32],value[16],value[9],value[8],value[7],value[6],value[5],value[4],value[3],value[2],value[1],value[0]};
  endfunction
  function automatic [47:0] repair85_expand_flight(input logic [26:0] value, input logic initial_value);
    repair85_expand_flight = {48{initial_value}};
    repair85_expand_flight[0] = value[0];
    repair85_expand_flight[1] = value[1];
    repair85_expand_flight[2] = value[2];
    repair85_expand_flight[3] = value[3];
    repair85_expand_flight[4] = value[4];
    repair85_expand_flight[5] = value[5];
    repair85_expand_flight[6] = value[6];
    repair85_expand_flight[7] = value[7];
    repair85_expand_flight[8] = value[8];
    repair85_expand_flight[9] = value[9];
    repair85_expand_flight[16] = value[10];
    repair85_expand_flight[32] = value[11];
    repair85_expand_flight[33] = value[12];
    repair85_expand_flight[34] = value[13];
    repair85_expand_flight[35] = value[14];
    repair85_expand_flight[36] = value[15];
    repair85_expand_flight[37] = value[16];
    repair85_expand_flight[38] = value[17];
    repair85_expand_flight[39] = value[18];
    repair85_expand_flight[40] = value[19];
    repair85_expand_flight[41] = value[20];
    repair85_expand_flight[42] = value[21];
    repair85_expand_flight[43] = value[22];
    repair85_expand_flight[44] = value[23];
    repair85_expand_flight[45] = value[24];
    repair85_expand_flight[46] = value[25];
    repair85_expand_flight[47] = value[26];
  endfunction
  function automatic [80:0] repair85_pack_opcode(input logic [191:0] value);
    repair85_pack_opcode = {value[191],value[189],value[188],value[187],value[185],value[184],value[183],value[181],value[180],value[179],value[177],value[176],value[175],value[173],value[172],value[171],value[169],value[168],value[167],value[165],value[164],value[163],value[161],value[160],value[159],value[157],value[156],value[155],value[153],value[152],value[151],value[149],value[148],value[147],value[145],value[144],value[143],value[141],value[140],value[139],value[137],value[136],value[135],value[133],value[132],value[131],value[129],value[128],value[67],value[65],value[64],value[39],value[37],value[36],value[35],value[33],value[32],value[31],value[29],value[28],value[27],value[25],value[24],value[23],value[21],value[20],value[19],value[17],value[16],value[15],value[13],value[12],value[11],value[9],value[8],value[7],value[5],value[4],value[3],value[1],value[0]};
  endfunction
  function automatic [191:0] repair85_expand_opcode(input logic [80:0] value, input logic initial_value);
    repair85_expand_opcode = {192{initial_value}};
    repair85_expand_opcode[0] = value[0];
    repair85_expand_opcode[1] = value[1];
    repair85_expand_opcode[3] = value[2];
    repair85_expand_opcode[4] = value[3];
    repair85_expand_opcode[5] = value[4];
    repair85_expand_opcode[7] = value[5];
    repair85_expand_opcode[8] = value[6];
    repair85_expand_opcode[9] = value[7];
    repair85_expand_opcode[11] = value[8];
    repair85_expand_opcode[12] = value[9];
    repair85_expand_opcode[13] = value[10];
    repair85_expand_opcode[15] = value[11];
    repair85_expand_opcode[16] = value[12];
    repair85_expand_opcode[17] = value[13];
    repair85_expand_opcode[19] = value[14];
    repair85_expand_opcode[20] = value[15];
    repair85_expand_opcode[21] = value[16];
    repair85_expand_opcode[23] = value[17];
    repair85_expand_opcode[24] = value[18];
    repair85_expand_opcode[25] = value[19];
    repair85_expand_opcode[27] = value[20];
    repair85_expand_opcode[28] = value[21];
    repair85_expand_opcode[29] = value[22];
    repair85_expand_opcode[31] = value[23];
    repair85_expand_opcode[32] = value[24];
    repair85_expand_opcode[33] = value[25];
    repair85_expand_opcode[35] = value[26];
    repair85_expand_opcode[36] = value[27];
    repair85_expand_opcode[37] = value[28];
    repair85_expand_opcode[39] = value[29];
    repair85_expand_opcode[64] = value[30];
    repair85_expand_opcode[65] = value[31];
    repair85_expand_opcode[67] = value[32];
    repair85_expand_opcode[128] = value[33];
    repair85_expand_opcode[129] = value[34];
    repair85_expand_opcode[131] = value[35];
    repair85_expand_opcode[132] = value[36];
    repair85_expand_opcode[133] = value[37];
    repair85_expand_opcode[135] = value[38];
    repair85_expand_opcode[136] = value[39];
    repair85_expand_opcode[137] = value[40];
    repair85_expand_opcode[139] = value[41];
    repair85_expand_opcode[140] = value[42];
    repair85_expand_opcode[141] = value[43];
    repair85_expand_opcode[143] = value[44];
    repair85_expand_opcode[144] = value[45];
    repair85_expand_opcode[145] = value[46];
    repair85_expand_opcode[147] = value[47];
    repair85_expand_opcode[148] = value[48];
    repair85_expand_opcode[149] = value[49];
    repair85_expand_opcode[151] = value[50];
    repair85_expand_opcode[152] = value[51];
    repair85_expand_opcode[153] = value[52];
    repair85_expand_opcode[155] = value[53];
    repair85_expand_opcode[156] = value[54];
    repair85_expand_opcode[157] = value[55];
    repair85_expand_opcode[159] = value[56];
    repair85_expand_opcode[160] = value[57];
    repair85_expand_opcode[161] = value[58];
    repair85_expand_opcode[163] = value[59];
    repair85_expand_opcode[164] = value[60];
    repair85_expand_opcode[165] = value[61];
    repair85_expand_opcode[167] = value[62];
    repair85_expand_opcode[168] = value[63];
    repair85_expand_opcode[169] = value[64];
    repair85_expand_opcode[171] = value[65];
    repair85_expand_opcode[172] = value[66];
    repair85_expand_opcode[173] = value[67];
    repair85_expand_opcode[175] = value[68];
    repair85_expand_opcode[176] = value[69];
    repair85_expand_opcode[177] = value[70];
    repair85_expand_opcode[179] = value[71];
    repair85_expand_opcode[180] = value[72];
    repair85_expand_opcode[181] = value[73];
    repair85_expand_opcode[183] = value[74];
    repair85_expand_opcode[184] = value[75];
    repair85_expand_opcode[185] = value[76];
    repair85_expand_opcode[187] = value[77];
    repair85_expand_opcode[188] = value[78];
    repair85_expand_opcode[189] = value[79];
    repair85_expand_opcode[191] = value[80];
  endfunction
  function automatic [107:0] repair85_pack_size(input logic [191:0] value);
    repair85_pack_size = {value[191],value[190],value[189],value[188],value[187],value[186],value[185],value[184],value[183],value[182],value[181],value[180],value[179],value[178],value[177],value[176],value[175],value[174],value[173],value[172],value[171],value[170],value[169],value[168],value[167],value[166],value[165],value[164],value[163],value[162],value[161],value[160],value[159],value[158],value[157],value[156],value[155],value[154],value[153],value[152],value[151],value[150],value[149],value[148],value[147],value[146],value[145],value[144],value[143],value[142],value[141],value[140],value[139],value[138],value[137],value[136],value[135],value[134],value[133],value[132],value[131],value[130],value[129],value[128],value[67],value[66],value[65],value[64],value[39],value[38],value[37],value[36],value[35],value[34],value[33],value[32],value[31],value[30],value[29],value[28],value[27],value[26],value[25],value[24],value[23],value[22],value[21],value[20],value[19],value[18],value[17],value[16],value[15],value[14],value[13],value[12],value[11],value[10],value[9],value[8],value[7],value[6],value[5],value[4],value[3],value[2],value[1],value[0]};
  endfunction
  function automatic [191:0] repair85_expand_size(input logic [107:0] value, input logic initial_value);
    repair85_expand_size = {192{initial_value}};
    repair85_expand_size[0] = value[0];
    repair85_expand_size[1] = value[1];
    repair85_expand_size[2] = value[2];
    repair85_expand_size[3] = value[3];
    repair85_expand_size[4] = value[4];
    repair85_expand_size[5] = value[5];
    repair85_expand_size[6] = value[6];
    repair85_expand_size[7] = value[7];
    repair85_expand_size[8] = value[8];
    repair85_expand_size[9] = value[9];
    repair85_expand_size[10] = value[10];
    repair85_expand_size[11] = value[11];
    repair85_expand_size[12] = value[12];
    repair85_expand_size[13] = value[13];
    repair85_expand_size[14] = value[14];
    repair85_expand_size[15] = value[15];
    repair85_expand_size[16] = value[16];
    repair85_expand_size[17] = value[17];
    repair85_expand_size[18] = value[18];
    repair85_expand_size[19] = value[19];
    repair85_expand_size[20] = value[20];
    repair85_expand_size[21] = value[21];
    repair85_expand_size[22] = value[22];
    repair85_expand_size[23] = value[23];
    repair85_expand_size[24] = value[24];
    repair85_expand_size[25] = value[25];
    repair85_expand_size[26] = value[26];
    repair85_expand_size[27] = value[27];
    repair85_expand_size[28] = value[28];
    repair85_expand_size[29] = value[29];
    repair85_expand_size[30] = value[30];
    repair85_expand_size[31] = value[31];
    repair85_expand_size[32] = value[32];
    repair85_expand_size[33] = value[33];
    repair85_expand_size[34] = value[34];
    repair85_expand_size[35] = value[35];
    repair85_expand_size[36] = value[36];
    repair85_expand_size[37] = value[37];
    repair85_expand_size[38] = value[38];
    repair85_expand_size[39] = value[39];
    repair85_expand_size[64] = value[40];
    repair85_expand_size[65] = value[41];
    repair85_expand_size[66] = value[42];
    repair85_expand_size[67] = value[43];
    repair85_expand_size[128] = value[44];
    repair85_expand_size[129] = value[45];
    repair85_expand_size[130] = value[46];
    repair85_expand_size[131] = value[47];
    repair85_expand_size[132] = value[48];
    repair85_expand_size[133] = value[49];
    repair85_expand_size[134] = value[50];
    repair85_expand_size[135] = value[51];
    repair85_expand_size[136] = value[52];
    repair85_expand_size[137] = value[53];
    repair85_expand_size[138] = value[54];
    repair85_expand_size[139] = value[55];
    repair85_expand_size[140] = value[56];
    repair85_expand_size[141] = value[57];
    repair85_expand_size[142] = value[58];
    repair85_expand_size[143] = value[59];
    repair85_expand_size[144] = value[60];
    repair85_expand_size[145] = value[61];
    repair85_expand_size[146] = value[62];
    repair85_expand_size[147] = value[63];
    repair85_expand_size[148] = value[64];
    repair85_expand_size[149] = value[65];
    repair85_expand_size[150] = value[66];
    repair85_expand_size[151] = value[67];
    repair85_expand_size[152] = value[68];
    repair85_expand_size[153] = value[69];
    repair85_expand_size[154] = value[70];
    repair85_expand_size[155] = value[71];
    repair85_expand_size[156] = value[72];
    repair85_expand_size[157] = value[73];
    repair85_expand_size[158] = value[74];
    repair85_expand_size[159] = value[75];
    repair85_expand_size[160] = value[76];
    repair85_expand_size[161] = value[77];
    repair85_expand_size[162] = value[78];
    repair85_expand_size[163] = value[79];
    repair85_expand_size[164] = value[80];
    repair85_expand_size[165] = value[81];
    repair85_expand_size[166] = value[82];
    repair85_expand_size[167] = value[83];
    repair85_expand_size[168] = value[84];
    repair85_expand_size[169] = value[85];
    repair85_expand_size[170] = value[86];
    repair85_expand_size[171] = value[87];
    repair85_expand_size[172] = value[88];
    repair85_expand_size[173] = value[89];
    repair85_expand_size[174] = value[90];
    repair85_expand_size[175] = value[91];
    repair85_expand_size[176] = value[92];
    repair85_expand_size[177] = value[93];
    repair85_expand_size[178] = value[94];
    repair85_expand_size[179] = value[95];
    repair85_expand_size[180] = value[96];
    repair85_expand_size[181] = value[97];
    repair85_expand_size[182] = value[98];
    repair85_expand_size[183] = value[99];
    repair85_expand_size[184] = value[100];
    repair85_expand_size[185] = value[101];
    repair85_expand_size[186] = value[102];
    repair85_expand_size[187] = value[103];
    repair85_expand_size[188] = value[104];
    repair85_expand_size[189] = value[105];
    repair85_expand_size[190] = value[106];
    repair85_expand_size[191] = value[107];
  endfunction
  function automatic [191:0] repair85_release_sizes(input logic [47:0] bitmap);
    for (integer i=0;i<48;i=i+1) repair85_release_sizes[4*i +: 4] = {4{bitmap[i]}};
  endfunction
  function automatic [2:0] repair85_opcode_response0(input logic [2:0] code);
    casez (code)
      3'b000:
        repair85_opcode_response0 = 3'h0;
      3'b001:
        repair85_opcode_response0 = 3'h0;
      3'b010:
        repair85_opcode_response0 = 3'h1;
      3'b011:
        repair85_opcode_response0 = 3'h1;
      3'b100:
        repair85_opcode_response0 = 3'h1;
      3'b101:
        repair85_opcode_response0 = 3'h2;
      3'b110:
        repair85_opcode_response0 = 3'h4;
      default:
        repair85_opcode_response0 = 3'h4;
    endcase
  endfunction
  function automatic [2:0] repair85_opcode_response1(input logic [2:0] code);
    casez (code)
      3'b000:
        repair85_opcode_response1 = 3'h0;
      3'b001:
        repair85_opcode_response1 = 3'h0;
      3'b010:
        repair85_opcode_response1 = 3'h1;
      3'b011:
        repair85_opcode_response1 = 3'h1;
      3'b100:
        repair85_opcode_response1 = 3'h1;
      3'b101:
        repair85_opcode_response1 = 3'h2;
      3'b110:
        repair85_opcode_response1 = 3'h5;
      default:
        repair85_opcode_response1 = 3'h4;
    endcase
  endfunction
  function automatic repair85_message_selected(input logic valid, input logic [2:0] opcode_value, expected_opcode, input logic reset_value);
    repair85_message_selected = valid & (opcode_value == expected_opcode) & ~reset_value;
  endfunction

  wire [31:0]  _plusarg_reader_out;
  wire [2:0]  _GEN = {io_in_a_bits_size};
  wire         _a_first_T_1 = io_in_a_ready & io_in_a_valid;
  reg  [2:0]   a_first_counter;
  reg  [2:0]   opcode;
  reg repair85_a_param_zero;
  reg  [2:0]   size;
  reg  [5:0]   source;
  reg  [12:0]  address;
  reg  [2:0]   d_first_counter;
  reg  [2:0]   opcode_1;

  reg  [2:0]   size_1;
  reg  [5:0]   source_1;

  reg [26:0] repair85_inflight;
  reg [80:0] repair85_inflight_opcodes;
  reg [107:0] repair85_inflight_sizes;
  reg  [2:0]   a_first_counter_1;
  wire         a_first_1 = a_first_counter_1 == 3'h0;
  reg  [2:0]   d_first_counter_1;
  wire         d_first_1 = d_first_counter_1 == 3'h0;
  wire [5:0] _GEN_0 = io_in_d_bits_source;
  wire [3:0] _a_opcode_lookup_T_1 = repair85_expand_opcode(repair85_inflight_opcodes,repair85_initial_zero) >> {_GEN_0, 2'h0};
  wire [5:0]  _GEN_1 = {io_in_a_bits_source};
  wire         _GEN_2 = _a_first_T_1 & a_first_1;
  wire         d_release_ack = io_in_d_bits_opcode == 3'h6;
  wire [5:0]  _GEN_3 = {io_in_d_bits_source};
  reg  [2:0]   casez_tmp;
  always @(*) begin
    casez_tmp = repair85_opcode_response0(io_in_a_bits_opcode);
  end // always @(*)
  reg  [2:0]   casez_tmp_0;
  always @(*) begin
    casez_tmp_0 = repair85_opcode_response1(io_in_a_bits_opcode);
  end // always @(*)
  reg  [2:0]   casez_tmp_1;
  always @(*) begin
    casez_tmp_1 = repair85_opcode_response0(_a_opcode_lookup_T_1[3:1]);
  end // always @(*)
  reg  [2:0]   casez_tmp_2;
  always @(*) begin
    casez_tmp_2 = repair85_opcode_response1(_a_opcode_lookup_T_1[3:1]);
  end // always @(*)
  reg  [31:0]  watchdog;



  reg  [2:0]   d_first_counter_2;
  wire         d_first_2 = d_first_counter_2 == 3'h0;
  reg  [31:0]  watchdog_1;
  `ifndef SYNTHESIS
    wire         _source_ok_WIRE_2 = io_in_a_bits_source == 6'h9;
    wire         _source_ok_WIRE_3 = io_in_a_bits_source == 6'h10;
    wire         source_ok = io_in_a_bits_source[5:4] == 2'h2 | ~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 | _source_ok_WIRE_2 | _source_ok_WIRE_3;
    wire [5:0]  _is_aligned_mask_T_1 = 13'h3F << _GEN;
    wire [5:0]   _GEN_4 = io_in_a_bits_address[5:0] & ~(_is_aligned_mask_T_1[5:0]);
    wire         _mask_T = io_in_a_bits_size > 3'h2;
    wire         mask_size = io_in_a_bits_size[1:0] == 2'h2;
    wire         mask_acc = _mask_T | mask_size & ~(io_in_a_bits_address[2]);
    wire         mask_acc_1 = _mask_T | mask_size & io_in_a_bits_address[2];
    wire         mask_size_1 = io_in_a_bits_size[1:0] == 2'h1;
    wire         mask_eq_2 = ~(io_in_a_bits_address[2]) & ~(io_in_a_bits_address[1]);
    wire         mask_acc_2 = mask_acc | mask_size_1 & mask_eq_2;
    wire         mask_eq_3 = ~(io_in_a_bits_address[2]) & io_in_a_bits_address[1];
    wire         mask_acc_3 = mask_acc | mask_size_1 & mask_eq_3;
    wire         mask_eq_4 = io_in_a_bits_address[2] & ~(io_in_a_bits_address[1]);
    wire         mask_acc_4 = mask_acc_1 | mask_size_1 & mask_eq_4;
    wire         mask_eq_5 = io_in_a_bits_address[2] & io_in_a_bits_address[1];
    wire         mask_acc_5 = mask_acc_1 | mask_size_1 & mask_eq_5;
    wire [7:0]   mask = {mask_acc_5 | mask_eq_5 & io_in_a_bits_address[0], mask_acc_5 | mask_eq_5 & ~(io_in_a_bits_address[0]), mask_acc_4 | mask_eq_4 & io_in_a_bits_address[0], mask_acc_4 | mask_eq_4 & ~(io_in_a_bits_address[0]), mask_acc_3 | mask_eq_3 & io_in_a_bits_address[0], mask_acc_3 | mask_eq_3 & ~(io_in_a_bits_address[0]), mask_acc_2 | mask_eq_2 & io_in_a_bits_address[0], mask_acc_2 | mask_eq_2 & ~(io_in_a_bits_address[0])};
    wire         _GEN_5 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h6, reset);
    wire         _GEN_6 = io_in_a_bits_size == 3'h6;
    wire         _GEN_7 = io_in_a_bits_param > 3'h2;
    wire         _GEN_8 = io_in_a_bits_mask != 8'hFF;
    wire         _GEN_9 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h7, reset);
    wire         _GEN_10 = io_in_a_bits_source[5:4] == 2'h2;
    wire         _GEN_11 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h4, reset);
    wire         _GEN_12 = io_in_a_bits_size != 3'h7 & io_in_a_bits_address[12];
    wire         _GEN_13 = io_in_a_bits_mask != mask;
    wire         _GEN_14 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h0, reset);
    wire         _GEN_15 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h1, reset);
    wire         _GEN_16 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h2, reset);
    wire         _GEN_17 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h3, reset);
    wire         _GEN_18 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h5, reset);
    wire         source_ok_1 = io_in_d_bits_source[5:4] == 2'h2 | io_in_d_bits_source[5:4] == 2'h0 & io_in_d_bits_source[3:0] < 4'h9 | io_in_d_bits_source == 6'h9 | io_in_d_bits_source == 6'h10;
    wire         _GEN_19 = repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h6, reset);
    wire         _GEN_20 = io_in_d_bits_size < 3'h3;
    wire         _GEN_21 = repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h4, reset);
    wire         _GEN_22 = io_in_d_bits_param == 2'h2;
    wire         _GEN_23 = repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h5, reset);
    wire         _GEN_24 = ~io_in_d_bits_denied | io_in_d_bits_corrupt;
    wire         _GEN_25 = repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h0, reset);
    wire         _GEN_26 = repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h1, reset);
    wire         _GEN_27 = repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h2, reset);
    wire         _GEN_28 = io_in_a_valid & (|a_first_counter) & ~reset;
    wire         _GEN_29 = io_in_d_valid & (|d_first_counter) & ~reset;
    wire         _same_cycle_resp_T_1 = io_in_a_valid & a_first_1;
    wire [26:0] _a_set_wo_ready_T = repair85_pack_flight(64'h1 << _GEN_1);
    wire [26:0]  a_set_wo_ready = _same_cycle_resp_T_1 ? _a_set_wo_ready_T[26:0] : 27'h0;
    wire         _GEN_30 = io_in_d_valid & d_first_1;
    wire         _GEN_31 = _GEN_30 & ~d_release_ack;
    wire         same_cycle_resp = _same_cycle_resp_T_1 & io_in_a_bits_source == io_in_d_bits_source;
    wire [5:0]  _GEN_32 = {io_in_d_bits_source};
    wire         _GEN_33 = _GEN_31 & same_cycle_resp & ~reset;
    wire         _GEN_34 = _GEN_31 & ~same_cycle_resp & ~reset;
    wire         _GEN_35 = io_in_d_valid & d_first_2 & d_release_ack & ~reset;
    wire [0:0]  _GEN_36 = repair85_expand_flight(repair85_inflight,repair85_initial_zero) >> io_in_a_bits_source;
    wire [0:0]  _GEN_37 = repair85_expand_flight(repair85_inflight,repair85_initial_zero) >> _GEN_32;
    wire [3:0] _a_size_lookup_T_1 = repair85_expand_size(repair85_inflight_sizes,repair85_initial_zero) >> {_GEN_0, 2'h0};
    wire [26:0] _d_clr_wo_ready_T = repair85_pack_flight(64'h1 << _GEN_3);
    wire [0:0]  _GEN_38 = {48{repair85_initial_zero}} >> _GEN_32;
    wire [3:0] _c_size_lookup_T_1 = repair85_release_sizes({48{repair85_initial_zero}}) >> {_GEN_0, 2'h0};
    `ifdef REPAIR85_DEFAULT_ASSERT_VERBOSE
    `ifdef REPAIR85_DEFAULT_STOP
    task repair85_check(input logic failed, input string diagnostic);
      if (failed) begin
        $error("%s", diagnostic);
        $fatal;
      end
    endtask
    always @(posedge clock) begin
      repair85_check((_GEN_5), "Assertion failed: 'A' channel carries AcquireBlock type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_5 & ~(~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 & _GEN_6 & io_in_a_bits_address[12])), "Assertion failed: 'A' channel carries AcquireBlock from a client which does not support Probe (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_5 & ~source_ok), "Assertion failed: 'A' channel AcquireBlock carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_5 & ~_mask_T), "Assertion failed: 'A' channel AcquireBlock smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_5 & (|_GEN_4)), "Assertion failed: 'A' channel AcquireBlock address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_5 & _GEN_7), "Assertion failed: 'A' channel AcquireBlock carries invalid grow param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_5 & _GEN_8), "Assertion failed: 'A' channel AcquireBlock contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_5 & io_in_a_bits_corrupt), "Assertion failed: 'A' channel AcquireBlock is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9), "Assertion failed: 'A' channel carries AcquirePerm type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & ~(~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 & _GEN_6 & io_in_a_bits_address[12])), "Assertion failed: 'A' channel carries AcquirePerm from a client which does not support Probe (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & ~source_ok), "Assertion failed: 'A' channel AcquirePerm carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & ~_mask_T), "Assertion failed: 'A' channel AcquirePerm smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & (|_GEN_4)), "Assertion failed: 'A' channel AcquirePerm address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & _GEN_7), "Assertion failed: 'A' channel AcquirePerm carries invalid grow param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & ~(|io_in_a_bits_param)), "Assertion failed: 'A' channel AcquirePerm requests NtoB (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & _GEN_8), "Assertion failed: 'A' channel AcquirePerm contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & io_in_a_bits_corrupt), "Assertion failed: 'A' channel AcquirePerm is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_11 & ~(_GEN_10 | ~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 | _source_ok_WIRE_2 | _source_ok_WIRE_3)), "Assertion failed: 'A' channel carries Get type which master claims it can't emit (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_11 & ~_GEN_12), "Assertion failed: 'A' channel carries Get type which slave claims it can't support (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_11 & ~source_ok), "Assertion failed: 'A' channel Get carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_11 & (|_GEN_4)), "Assertion failed: 'A' channel Get address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_11 & (|io_in_a_bits_param)), "Assertion failed: 'A' channel Get carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_11 & _GEN_13), "Assertion failed: 'A' channel Get contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_11 & io_in_a_bits_corrupt), "Assertion failed: 'A' channel Get is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_14 & ~((_GEN_10 | ~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 | _source_ok_WIRE_2 | _source_ok_WIRE_3) & _GEN_12)), "Assertion failed: 'A' channel carries PutFull type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_14 & ~source_ok), "Assertion failed: 'A' channel PutFull carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_14 & (|_GEN_4)), "Assertion failed: 'A' channel PutFull address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_14 & (|io_in_a_bits_param)), "Assertion failed: 'A' channel PutFull carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_14 & _GEN_13), "Assertion failed: 'A' channel PutFull contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_15 & ~((_GEN_10 | ~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 | _source_ok_WIRE_2 | _source_ok_WIRE_3) & _GEN_12)), "Assertion failed: 'A' channel carries PutPartial type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_15 & ~source_ok), "Assertion failed: 'A' channel PutPartial carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_15 & (|_GEN_4)), "Assertion failed: 'A' channel PutPartial address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_15 & (|io_in_a_bits_param)), "Assertion failed: 'A' channel PutPartial carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_15 & (|(io_in_a_bits_mask & ~mask))), "Assertion failed: 'A' channel PutPartial contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_16), "Assertion failed: 'A' channel carries Arithmetic type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_16 & ~source_ok), "Assertion failed: 'A' channel Arithmetic carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_16 & (|_GEN_4)), "Assertion failed: 'A' channel Arithmetic address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_16 & io_in_a_bits_param > 3'h4), "Assertion failed: 'A' channel Arithmetic carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_16 & _GEN_13), "Assertion failed: 'A' channel Arithmetic contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_17), "Assertion failed: 'A' channel carries Logical type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_17 & ~source_ok), "Assertion failed: 'A' channel Logical carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_17 & (|_GEN_4)), "Assertion failed: 'A' channel Logical address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_17 & io_in_a_bits_param[2]), "Assertion failed: 'A' channel Logical carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_17 & _GEN_13), "Assertion failed: 'A' channel Logical contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_18), "Assertion failed: 'A' channel carries Hint type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_18 & ~source_ok), "Assertion failed: 'A' channel Hint carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_18 & (|_GEN_4)), "Assertion failed: 'A' channel Hint address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_18 & (|(io_in_a_bits_param[2:1]))), "Assertion failed: 'A' channel Hint carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_18 & _GEN_13), "Assertion failed: 'A' channel Hint contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_18 & io_in_a_bits_corrupt), "Assertion failed: 'A' channel Hint is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((io_in_d_valid & ~reset & (&io_in_d_bits_opcode)), "Assertion failed: 'D' channel has invalid opcode (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_19 & ~source_ok_1), "Assertion failed: 'D' channel ReleaseAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_19 & _GEN_20), "Assertion failed: 'D' channel ReleaseAck smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_19 & (|io_in_d_bits_param)), "Assertion failed: 'D' channel ReleaseeAck carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_19 & io_in_d_bits_corrupt), "Assertion failed: 'D' channel ReleaseAck is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_19 & io_in_d_bits_denied), "Assertion failed: 'D' channel ReleaseAck is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_21 & ~source_ok_1), "Assertion failed: 'D' channel Grant carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_21), "Assertion failed: 'D' channel Grant carries invalid sink ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_21 & _GEN_20), "Assertion failed: 'D' channel Grant smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_21 & (&io_in_d_bits_param)), "Assertion failed: 'D' channel Grant carries invalid cap param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_21 & _GEN_22), "Assertion failed: 'D' channel Grant carries toN param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_21 & io_in_d_bits_corrupt), "Assertion failed: 'D' channel Grant is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_21 & io_in_d_bits_denied), "Assertion failed: 'D' channel Grant is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_23 & ~source_ok_1), "Assertion failed: 'D' channel GrantData carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_23), "Assertion failed: 'D' channel GrantData carries invalid sink ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_23 & _GEN_20), "Assertion failed: 'D' channel GrantData smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_23 & (&io_in_d_bits_param)), "Assertion failed: 'D' channel GrantData carries invalid cap param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_23 & _GEN_22), "Assertion failed: 'D' channel GrantData carries toN param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_23 & ~_GEN_24), "Assertion failed: 'D' channel GrantData is denied but not corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_23 & io_in_d_bits_denied), "Assertion failed: 'D' channel GrantData is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_25 & ~source_ok_1), "Assertion failed: 'D' channel AccessAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_25 & (|io_in_d_bits_param)), "Assertion failed: 'D' channel AccessAck carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_25 & io_in_d_bits_corrupt), "Assertion failed: 'D' channel AccessAck is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_25 & io_in_d_bits_denied), "Assertion failed: 'D' channel AccessAck is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_26 & ~source_ok_1), "Assertion failed: 'D' channel AccessAckData carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_26 & (|io_in_d_bits_param)), "Assertion failed: 'D' channel AccessAckData carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_26 & ~_GEN_24), "Assertion failed: 'D' channel AccessAckData is denied but not corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_26 & io_in_d_bits_denied), "Assertion failed: 'D' channel AccessAckData is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_27 & ~source_ok_1), "Assertion failed: 'D' channel HintAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_27 & (|io_in_d_bits_param)), "Assertion failed: 'D' channel HintAck carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_27 & io_in_d_bits_corrupt), "Assertion failed: 'D' channel HintAck is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_27 & io_in_d_bits_denied), "Assertion failed: 'D' channel HintAck is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_28 & io_in_a_bits_opcode != opcode), "Assertion failed: 'A' channel opcode changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_28 & io_in_a_bits_param != {3{repair85_a_param_zero}}), "Assertion failed: 'A' channel param changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_28 & io_in_a_bits_size != size), "Assertion failed: 'A' channel size changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_28 & io_in_a_bits_source != source), "Assertion failed: 'A' channel source changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_28 & io_in_a_bits_address != address), "Assertion failed: 'A' channel address changed with multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_29 & io_in_d_bits_opcode != opcode_1), "Assertion failed: 'D' channel opcode changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_29 & io_in_d_bits_param != {2{repair85_d_zero}}), "Assertion failed: 'D' channel param changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_29 & io_in_d_bits_size != size_1), "Assertion failed: 'D' channel size changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_29 & io_in_d_bits_source != source_1), "Assertion failed: 'D' channel source changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_29 & io_in_d_bits_sink != repair85_d_zero), "Assertion failed: 'D' channel sink changed with multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_29 & io_in_d_bits_denied != repair85_d_zero), "Assertion failed: 'D' channel denied changed with multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_2 & ~reset & _GEN_36[0]), "Assertion failed: 'A' channel re-used a source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_31 & ~reset & ~(_GEN_37[0] | same_cycle_resp)), "Assertion failed: 'D' channel acknowledged for nothing inflight (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_33 & ~(io_in_d_bits_opcode == casez_tmp | io_in_d_bits_opcode == casez_tmp_0)), "Assertion failed: 'D' channel contains improper opcode response (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_33 & io_in_a_bits_size != io_in_d_bits_size), "Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_34 & ~(io_in_d_bits_opcode == casez_tmp_1 | io_in_d_bits_opcode == casez_tmp_2)), "Assertion failed: 'D' channel contains improper opcode response (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_34 & io_in_d_bits_size != _a_size_lookup_T_1[3:1]), "Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_30 & a_first_1 & io_in_a_valid & io_in_a_bits_source == io_in_d_bits_source & ~d_release_ack & ~reset & ~(~io_in_d_ready | io_in_a_ready)), "Assertion failed: ready check\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((~reset & ~(a_set_wo_ready != (_GEN_31 ? _d_clr_wo_ready_T[26:0] : 27'h0) | a_set_wo_ready == 27'h0)), "Assertion failed: 'A' and 'D' concurrent, despite minlatency 2 (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((~reset & ~(repair85_expand_flight(repair85_inflight,repair85_initial_zero) == 48'h0 | _plusarg_reader_out == 32'h0 | watchdog < _plusarg_reader_out)), "Assertion failed: TileLink timeout expired (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_35 & ~(_GEN_38[0])), "Assertion failed: 'D' channel acknowledged for nothing inflight (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_35 & io_in_d_bits_size != _c_size_lookup_T_1[3:1]), "Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((~reset & ~({48{repair85_initial_zero}} == 48'h0 | _plusarg_reader_out == 32'h0 | watchdog_1 < _plusarg_reader_out)), "Assertion failed: TileLink timeout expired (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
    end // always @(posedge)
    `else
    always @(posedge clock) begin
      if (_GEN_5) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquireBlock type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & ~(~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 & _GEN_6 & io_in_a_bits_address[12])) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquireBlock from a client which does not support Probe (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & ~_mask_T) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & _GEN_7) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock carries invalid grow param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & _GEN_8) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquirePerm type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & ~(~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 & _GEN_6 & io_in_a_bits_address[12])) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquirePerm from a client which does not support Probe (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & ~_mask_T) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & _GEN_7) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm carries invalid grow param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & ~(|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm requests NtoB (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & _GEN_8) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & ~(_GEN_10 | ~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 | _source_ok_WIRE_2 | _source_ok_WIRE_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Get type which master claims it can't emit (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & ~_GEN_12) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Get type which slave claims it can't support (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & (|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & _GEN_13) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & ~((_GEN_10 | ~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 | _source_ok_WIRE_2 | _source_ok_WIRE_3) & _GEN_12)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries PutFull type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & (|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & _GEN_13) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & ~((_GEN_10 | ~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 | _source_ok_WIRE_2 | _source_ok_WIRE_3) & _GEN_12)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries PutPartial type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & (|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & (|(io_in_a_bits_mask & ~mask))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Arithmetic type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & io_in_a_bits_param > 3'h4) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & _GEN_13) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Logical type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & io_in_a_bits_param[2]) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & _GEN_13) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Hint type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & (|(io_in_a_bits_param[2:1]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & _GEN_13) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (io_in_d_valid & ~reset & (&io_in_d_bits_opcode)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel has invalid opcode (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_19 & ~source_ok_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_19 & _GEN_20) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseAck smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_19 & (|io_in_d_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseeAck carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_19 & io_in_d_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseAck is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_19 & io_in_d_bits_denied) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseAck is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & ~source_ok_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant carries invalid sink ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & _GEN_20) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & (&io_in_d_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant carries invalid cap param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & _GEN_22) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant carries toN param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & io_in_d_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & io_in_d_bits_denied) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & ~source_ok_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData carries invalid sink ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & _GEN_20) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & (&io_in_d_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData carries invalid cap param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & _GEN_22) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData carries toN param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & ~_GEN_24) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData is denied but not corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & io_in_d_bits_denied) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_25 & ~source_ok_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_25 & (|io_in_d_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAck carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_25 & io_in_d_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAck is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_25 & io_in_d_bits_denied) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAck is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_26 & ~source_ok_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAckData carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_26 & (|io_in_d_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAckData carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_26 & ~_GEN_24) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAckData is denied but not corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_26 & io_in_d_bits_denied) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAckData is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_27 & ~source_ok_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel HintAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_27 & (|io_in_d_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel HintAck carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_27 & io_in_d_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel HintAck is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_27 & io_in_d_bits_denied) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel HintAck is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & io_in_a_bits_opcode != opcode) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel opcode changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & io_in_a_bits_param != {3{repair85_a_param_zero}}) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel param changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & io_in_a_bits_size != size) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel size changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & io_in_a_bits_source != source) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel source changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & io_in_a_bits_address != address) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel address changed with multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_29 & io_in_d_bits_opcode != opcode_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel opcode changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_29 & io_in_d_bits_param != {2{repair85_d_zero}}) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel param changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_29 & io_in_d_bits_size != size_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel size changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_29 & io_in_d_bits_source != source_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel source changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_29 & io_in_d_bits_sink != repair85_d_zero) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel sink changed with multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_29 & io_in_d_bits_denied != repair85_d_zero) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel denied changed with multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_2 & ~reset & _GEN_36[0]) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel re-used a source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_31 & ~reset & ~(_GEN_37[0] | same_cycle_resp)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel acknowledged for nothing inflight (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_33 & ~(io_in_d_bits_opcode == casez_tmp | io_in_d_bits_opcode == casez_tmp_0)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper opcode response (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_33 & io_in_a_bits_size != io_in_d_bits_size) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_34 & ~(io_in_d_bits_opcode == casez_tmp_1 | io_in_d_bits_opcode == casez_tmp_2)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper opcode response (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_34 & io_in_d_bits_size != _a_size_lookup_T_1[3:1]) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_30 & a_first_1 & io_in_a_valid & io_in_a_bits_source == io_in_d_bits_source & ~d_release_ack & ~reset & ~(~io_in_d_ready | io_in_a_ready)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: ready check\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (~reset & ~(a_set_wo_ready != (_GEN_31 ? _d_clr_wo_ready_T[26:0] : 27'h0) | a_set_wo_ready == 27'h0)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' and 'D' concurrent, despite minlatency 2 (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (~reset & ~(repair85_expand_flight(repair85_inflight,repair85_initial_zero) == 48'h0 | _plusarg_reader_out == 32'h0 | watchdog < _plusarg_reader_out)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: TileLink timeout expired (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_35 & ~(_GEN_38[0])) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel acknowledged for nothing inflight (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_35 & io_in_d_bits_size != _c_size_lookup_T_1[3:1]) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (~reset & ~({48{repair85_initial_zero}} == 48'h0 | _plusarg_reader_out == 32'h0 | watchdog_1 < _plusarg_reader_out)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: TileLink timeout expired (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
    end // always @(posedge)
    `endif
    `else
    always @(posedge clock) begin
      if (_GEN_5) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquireBlock type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & ~(~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 & _GEN_6 & io_in_a_bits_address[12])) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquireBlock from a client which does not support Probe (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & ~_mask_T) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & _GEN_7) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock carries invalid grow param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & _GEN_8) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_5 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquirePerm type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & ~(~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 & _GEN_6 & io_in_a_bits_address[12])) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquirePerm from a client which does not support Probe (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & ~_mask_T) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & _GEN_7) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm carries invalid grow param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & ~(|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm requests NtoB (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & _GEN_8) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & ~(_GEN_10 | ~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 | _source_ok_WIRE_2 | _source_ok_WIRE_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Get type which master claims it can't emit (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & ~_GEN_12) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Get type which slave claims it can't support (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & (|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & _GEN_13) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_11 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & ~((_GEN_10 | ~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 | _source_ok_WIRE_2 | _source_ok_WIRE_3) & _GEN_12)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries PutFull type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & (|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & _GEN_13) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & ~((_GEN_10 | ~(|(io_in_a_bits_source[5:4])) & io_in_a_bits_source[3:0] < 4'h9 | _source_ok_WIRE_2 | _source_ok_WIRE_3) & _GEN_12)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries PutPartial type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & (|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & (|(io_in_a_bits_mask & ~mask))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Arithmetic type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & io_in_a_bits_param > 3'h4) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & _GEN_13) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Logical type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & io_in_a_bits_param[2]) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & _GEN_13) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Hint type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & ~source_ok) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & (|_GEN_4)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint address not aligned to size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & (|(io_in_a_bits_param[2:1]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & _GEN_13) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint contains invalid mask (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (io_in_d_valid & ~reset & (&io_in_d_bits_opcode)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel has invalid opcode (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_19 & ~source_ok_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_19 & _GEN_20) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseAck smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_19 & (|io_in_d_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseeAck carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_19 & io_in_d_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseAck is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_19 & io_in_d_bits_denied) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseAck is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & ~source_ok_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant carries invalid sink ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & _GEN_20) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & (&io_in_d_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant carries invalid cap param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & _GEN_22) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant carries toN param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & io_in_d_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & io_in_d_bits_denied) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & ~source_ok_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData carries invalid sink ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & _GEN_20) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData smaller than a beat (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & (&io_in_d_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData carries invalid cap param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & _GEN_22) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData carries toN param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & ~_GEN_24) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData is denied but not corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & io_in_d_bits_denied) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_25 & ~source_ok_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_25 & (|io_in_d_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAck carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_25 & io_in_d_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAck is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_25 & io_in_d_bits_denied) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAck is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_26 & ~source_ok_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAckData carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_26 & (|io_in_d_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAckData carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_26 & ~_GEN_24) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAckData is denied but not corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_26 & io_in_d_bits_denied) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAckData is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_27 & ~source_ok_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel HintAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_27 & (|io_in_d_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel HintAck carries invalid param (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_27 & io_in_d_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel HintAck is corrupt (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_27 & io_in_d_bits_denied) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel HintAck is denied (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & io_in_a_bits_opcode != opcode) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel opcode changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & io_in_a_bits_param != {3{repair85_a_param_zero}}) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel param changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & io_in_a_bits_size != size) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel size changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & io_in_a_bits_source != source) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel source changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & io_in_a_bits_address != address) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel address changed with multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_29 & io_in_d_bits_opcode != opcode_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel opcode changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_29 & io_in_d_bits_param != {2{repair85_d_zero}}) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel param changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_29 & io_in_d_bits_size != size_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel size changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_29 & io_in_d_bits_source != source_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel source changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_29 & io_in_d_bits_sink != repair85_d_zero) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel sink changed with multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_29 & io_in_d_bits_denied != repair85_d_zero) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel denied changed with multibeat operation (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_2 & ~reset & _GEN_36[0]) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel re-used a source ID (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_31 & ~reset & ~(_GEN_37[0] | same_cycle_resp)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel acknowledged for nothing inflight (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_33 & ~(io_in_d_bits_opcode == casez_tmp | io_in_d_bits_opcode == casez_tmp_0)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper opcode response (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_33 & io_in_a_bits_size != io_in_d_bits_size) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_34 & ~(io_in_d_bits_opcode == casez_tmp_1 | io_in_d_bits_opcode == casez_tmp_2)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper opcode response (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_34 & io_in_d_bits_size != _a_size_lookup_T_1[3:1]) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_30 & a_first_1 & io_in_a_valid & io_in_a_bits_source == io_in_d_bits_source & ~d_release_ack & ~reset & ~(~io_in_d_ready | io_in_a_ready)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: ready check\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (~reset & ~(a_set_wo_ready != (_GEN_31 ? _d_clr_wo_ready_T[26:0] : 27'h0) | a_set_wo_ready == 27'h0)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' and 'D' concurrent, despite minlatency 2 (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (~reset & ~(repair85_expand_flight(repair85_inflight,repair85_initial_zero) == 48'h0 | _plusarg_reader_out == 32'h0 | watchdog < _plusarg_reader_out)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: TileLink timeout expired (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_35 & ~(_GEN_38[0])) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel acknowledged for nothing inflight (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_35 & io_in_d_bits_size != _c_size_lookup_T_1[3:1]) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (~reset & ~({48{repair85_initial_zero}} == 48'h0 | _plusarg_reader_out == 32'h0 | watchdog_1 < _plusarg_reader_out)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: TileLink timeout expired (connected at generators/rocket-chip/src/main/scala/subsystem/PeripheryBus.scala:55:7)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
    end // always @(posedge)
    `endif
  `endif // not def SYNTHESIS
  wire [5:0]  _a_first_beats1_decode_T_1 = 13'h3F << _GEN;
  wire [5:0]  _a_first_beats1_decode_T_5 = 13'h3F << _GEN;
  wire [2:0]  _GEN_39 = {io_in_d_bits_size};
  wire [5:0]  _d_first_beats1_decode_T_1 = 13'h3F << _GEN_39;
  wire [5:0]  _d_first_beats1_decode_T_5 = 13'h3F << _GEN_39;
  wire [5:0]  _d_first_beats1_decode_T_9 = 13'h3F << _GEN_39;
  wire [5:0] _GEN_40 = io_in_a_bits_source;
  wire [5:0] _GEN_41 = io_in_d_bits_source;
  wire [26:0] repair85_d_clr_T = repair85_pack_flight(64'h1 << _GEN_3);
  wire [26:0] repair85_a_set_T = repair85_pack_flight(64'h1 << _GEN_1);
  wire [80:0] repair85_d_opcodes_clr_T_5 = repair85_pack_opcode(527'hF << {_GEN_41, 2'h0});
  wire [80:0] repair85_a_opcodes_set_T_1 = repair85_pack_opcode({511'h0, _GEN_2 ? {io_in_a_bits_opcode, 1'h1} : 4'h0} << {_GEN_40, 2'h0});
  wire [107:0] repair85_d_sizes_clr_T_5 = repair85_pack_size(527'hF << {_GEN_41, 2'h0});
  wire [107:0] repair85_a_sizes_set_T_1 = repair85_pack_size({511'h0, _GEN_2 ? {io_in_a_bits_size, 1'h1} : 4'h0} << {_GEN_40, 2'h0});


  wire         _d_first_T_2 = io_in_d_ready & io_in_d_valid;
  wire         _GEN_42 = _d_first_T_2 & d_first_1 & ~d_release_ack;
  wire         _GEN_43 = _d_first_T_2 & d_first_2 & d_release_ack;
  always @(posedge clock) begin
    if (reset) begin
      a_first_counter <= 3'h0;
      d_first_counter <= 3'h0;
      repair85_inflight <= 27'h0;
      repair85_inflight_opcodes <= 81'h0;
      repair85_inflight_sizes <= 108'h0;
      a_first_counter_1 <= 3'h0;
      d_first_counter_1 <= 3'h0;
      watchdog <= 32'h0;
      repair85_initial_zero <= 1'b0;

      d_first_counter_2 <= 3'h0;
      watchdog_1 <= 32'h0;
    end
    else begin
      if (_a_first_T_1) begin
        if (|a_first_counter)
          a_first_counter <= a_first_counter - 3'h1;
        else
          a_first_counter <= io_in_a_bits_opcode[2] ? 3'h0 : ~(_a_first_beats1_decode_T_1[5:3]);
        if (a_first_1)
          a_first_counter_1 <= io_in_a_bits_opcode[2] ? 3'h0 : ~(_a_first_beats1_decode_T_5[5:3]);
        else
          a_first_counter_1 <= a_first_counter_1 - 3'h1;
      end
      if (_d_first_T_2) begin
        if (|d_first_counter)
          d_first_counter <= d_first_counter - 3'h1;
        else
          d_first_counter <= io_in_d_bits_opcode[0] ? ~(_d_first_beats1_decode_T_1[5:3]) : 3'h0;
        if (d_first_1)
          d_first_counter_1 <= io_in_d_bits_opcode[0] ? ~(_d_first_beats1_decode_T_5[5:3]) : 3'h0;
        else
          d_first_counter_1 <= d_first_counter_1 - 3'h1;
        if (d_first_2)
          d_first_counter_2 <= io_in_d_bits_opcode[0] ? ~(_d_first_beats1_decode_T_9[5:3]) : 3'h0;
        else
          d_first_counter_2 <= d_first_counter_2 - 3'h1;
        watchdog_1 <= 32'h0;
      end
      else
        watchdog_1 <= watchdog_1 + 32'h1;
      repair85_inflight <= (repair85_inflight | (_GEN_2 ? repair85_a_set_T : 27'h0)) & ~(_GEN_42 ? repair85_d_clr_T : 27'h0);
      repair85_inflight_opcodes <= (repair85_inflight_opcodes | (_GEN_2 ? repair85_a_opcodes_set_T_1 : 81'h0)) & ~(_GEN_42 ? repair85_d_opcodes_clr_T_5 : 81'h0);
      repair85_inflight_sizes <= (repair85_inflight_sizes | (_GEN_2 ? repair85_a_sizes_set_T_1 : 108'h0)) & ~(_GEN_42 ? repair85_d_sizes_clr_T_5 : 108'h0);
      if (_a_first_T_1 | _d_first_T_2)
        watchdog <= 32'h0;
      else
        watchdog <= watchdog + 32'h1;


    end
    if (_a_first_T_1 & ~(|a_first_counter)) begin
      opcode <= io_in_a_bits_opcode;
      repair85_a_param_zero <= io_in_a_bits_param[0];
      size <= io_in_a_bits_size;
      source <= io_in_a_bits_source;
      address <= io_in_a_bits_address;
    end
    if (_d_first_T_2 & ~(|d_first_counter)) begin
      opcode_1 <= io_in_d_bits_opcode;
      repair85_d_zero <= io_in_d_bits_sink;

      size_1 <= io_in_d_bits_size;
      source_1 <= io_in_d_bits_source;

    end
  end // always @(posedge)
  plusarg_reader #(
    .DEFAULT(0),
    .FORMAT("tilelink_timeout=%d"),
    .WIDTH(32)
  ) plusarg_reader (
    .out (_plusarg_reader_out)
  );

endmodule

