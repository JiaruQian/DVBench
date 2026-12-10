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

module TLMonitor_34(
  input        clock,
               reset,
               io_in_a_ready,
               io_in_a_valid,
  input [2:0]  io_in_a_bits_opcode,
               io_in_a_bits_param,
  input [1:0]  io_in_a_bits_size,
  input [9:0]  io_in_a_bits_source,
  input [27:0] io_in_a_bits_address,
  input [7:0]  io_in_a_bits_mask,
  input        io_in_a_bits_corrupt,
               io_in_d_ready,
               io_in_d_valid,
  input [2:0]  io_in_d_bits_opcode,
  input [1:0]  io_in_d_bits_size,
  input [9:0]  io_in_d_bits_source
);

  reg repair85_release_initial;
  function automatic repair85_first_beat(input logic fire, input logic counter);
    repair85_first_beat = fire & ~counter;
  endfunction
  function automatic [2304:0] repair85_pack_size_mask(input logic [3071:0] value);
    repair85_pack_size_mask[2304] = value[3];
    for (integer i=0;i<768;i=i+1) repair85_pack_size_mask[3*i +: 3] = value[4*i +: 3];
  endfunction
  function automatic [3071:0] repair85_expand_size_mask(input logic [2304:0] value);
    for (integer i=0;i<768;i=i+1) repair85_expand_size_mask[4*i +: 4] = {value[2304],value[3*i +: 3]};
  endfunction
  function automatic [3071:0] repair85_release_sizes(input logic [767:0] bitmap);
    for (integer i=0;i<768;i=i+1) repair85_release_sizes[4*i +: 4] = {4{bitmap[i]}};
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
  wire [31:0]   _plusarg_reader_1_out;
  wire [31:0]   _plusarg_reader_out;
  wire          a_first_done = io_in_a_ready & io_in_a_valid;

  reg  [2:0]    opcode;
  reg  [2:0]    param;
  reg  [1:0]    size;
  reg  [9:0]    source;
  reg  [27:0]   address;

  reg  [2:0]    opcode_1;
  reg  [1:0]    size_1;
  reg  [9:0]    source_1;
  reg  [767:0]  inflight;
  reg  [3071:0] inflight_opcodes;
  reg  [3071:0] inflight_sizes;

  wire [11:0] _GEN = {io_in_d_bits_source, 2'h0};
  wire [3:0] _a_opcode_lookup_T_1 = inflight_opcodes >> _GEN;
  wire [9:0] _GEN_0 = {io_in_a_bits_source};
  wire          _GEN_1 = repair85_first_beat(a_first_done,repair85_release_initial);
  wire          d_release_ack = io_in_d_bits_opcode == 3'h6;
  wire [9:0] _GEN_2 = {io_in_d_bits_source};
  reg  [2:0]    casez_tmp;
  always @(*) begin
    casez_tmp = repair85_opcode_response0(io_in_a_bits_opcode);
  end // always @(*)
  reg  [2:0]    casez_tmp_0;
  always @(*) begin
    casez_tmp_0 = repair85_opcode_response1(io_in_a_bits_opcode);
  end // always @(*)
  reg  [2:0]    casez_tmp_1;
  always @(*) begin
    casez_tmp_1 = repair85_opcode_response0(_a_opcode_lookup_T_1[3:1]);
  end // always @(*)
  reg  [2:0]    casez_tmp_2;
  always @(*) begin
    casez_tmp_2 = repair85_opcode_response1(_a_opcode_lookup_T_1[3:1]);
  end // always @(*)
  reg  [31:0]   watchdog;



  reg  [31:0]   watchdog_1;
  `ifndef SYNTHESIS
    wire [2:0]    _is_aligned_mask_T_1 = 6'h7 << io_in_a_bits_size;
    wire [2:0]    _GEN_3 = io_in_a_bits_address[2:0] & ~(_is_aligned_mask_T_1[2:0]);
    wire          mask_size = io_in_a_bits_size == 2'h2;
    wire          mask_acc = (&io_in_a_bits_size) | mask_size & ~(io_in_a_bits_address[2]);
    wire          mask_acc_1 = (&io_in_a_bits_size) | mask_size & io_in_a_bits_address[2];
    wire          mask_size_1 = io_in_a_bits_size == 2'h1;
    wire          mask_eq_2 = ~(io_in_a_bits_address[2]) & ~(io_in_a_bits_address[1]);
    wire          mask_acc_2 = mask_acc | mask_size_1 & mask_eq_2;
    wire          mask_eq_3 = ~(io_in_a_bits_address[2]) & io_in_a_bits_address[1];
    wire          mask_acc_3 = mask_acc | mask_size_1 & mask_eq_3;
    wire          mask_eq_4 = io_in_a_bits_address[2] & ~(io_in_a_bits_address[1]);
    wire          mask_acc_4 = mask_acc_1 | mask_size_1 & mask_eq_4;
    wire          mask_eq_5 = io_in_a_bits_address[2] & io_in_a_bits_address[1];
    wire          mask_acc_5 = mask_acc_1 | mask_size_1 & mask_eq_5;
    wire [7:0]    mask = {mask_acc_5 | mask_eq_5 & io_in_a_bits_address[0], mask_acc_5 | mask_eq_5 & ~(io_in_a_bits_address[0]), mask_acc_4 | mask_eq_4 & io_in_a_bits_address[0], mask_acc_4 | mask_eq_4 & ~(io_in_a_bits_address[0]), mask_acc_3 | mask_eq_3 & io_in_a_bits_address[0], mask_acc_3 | mask_eq_3 & ~(io_in_a_bits_address[0]), mask_acc_2 | mask_eq_2 & io_in_a_bits_address[0], mask_acc_2 | mask_eq_2 & ~(io_in_a_bits_address[0])};
    wire          _GEN_4 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h6, reset);
    wire          _GEN_5 = io_in_a_bits_param > 3'h2;
    wire          _GEN_6 = io_in_a_bits_mask != 8'hFF;
    wire          _GEN_7 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h7, reset);
    wire          _GEN_8 = io_in_a_bits_source[9:8] != 2'h3;
    wire          _GEN_9 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h4, reset);
    wire          _GEN_10 = io_in_a_bits_address[27:26] != 2'h3;
    wire          _GEN_11 = io_in_a_bits_mask != mask;
    wire          _GEN_12 = _GEN_8 & ~_GEN_10;
    wire          _GEN_13 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h0, reset);
    wire          _GEN_14 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h1, reset);
    wire          _GEN_15 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h2, reset);
    wire          _GEN_16 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h3, reset);
    wire          _GEN_17 = repair85_message_selected(io_in_a_valid, io_in_a_bits_opcode, 3'h5, reset);
    wire          _GEN_18 = repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h6, reset);
    wire          _GEN_19 = io_in_d_bits_size != 2'h3;
    wire          _GEN_20 = repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h4, reset);
    wire          _GEN_21 = repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h5, reset);
    wire          _GEN_22 = io_in_a_valid & repair85_release_initial & ~reset;
    wire          _GEN_23 = io_in_d_valid & repair85_release_initial & ~reset;
    wire          _same_cycle_resp_T_1 = repair85_first_beat(io_in_a_valid,repair85_release_initial);
    wire [767:0] _a_set_wo_ready_T = 1024'h1 << _GEN_0;
    wire [767:0]  a_set_wo_ready = _same_cycle_resp_T_1 ? _a_set_wo_ready_T[767:0] : 768'h0;
    wire          _GEN_24 = repair85_first_beat(io_in_d_valid,repair85_release_initial);
    wire          _GEN_25 = _GEN_24 & ~d_release_ack;
    wire          same_cycle_resp = _same_cycle_resp_T_1 & io_in_a_bits_source == io_in_d_bits_source;
    wire [9:0]  _GEN_26 = {io_in_d_bits_source};
    wire          _GEN_27 = _GEN_25 & same_cycle_resp & ~reset;
    wire          _GEN_28 = _GEN_25 & ~same_cycle_resp & ~reset;
    wire [3:0]    _GEN_29 = {2'h0, io_in_d_bits_size};
    wire          _GEN_30 = repair85_first_beat(io_in_d_valid,repair85_release_initial) & d_release_ack & ~reset;
    wire [0:0]  _GEN_31 = inflight >> io_in_a_bits_source;
    wire [0:0]  _GEN_32 = inflight >> _GEN_26;
    wire [3:0] _a_size_lookup_T_1 = inflight_sizes >> _GEN;
    wire [767:0] _d_clr_wo_ready_T = 1024'h1 << _GEN_2;
    wire [0:0]  _GEN_33 = {768{repair85_release_initial}} >> _GEN_26;
    wire [3:0] _c_size_lookup_T_1 = repair85_release_sizes({768{repair85_release_initial}}) >> _GEN;
    `ifdef REPAIR85_DEFAULT_ASSERT_VERBOSE
    `ifdef REPAIR85_DEFAULT_STOP
    task repair85_check(input logic failed, input string diagnostic);
      if (failed) begin
        $error("%s", diagnostic);
        $fatal;
      end
    endtask
    always @(posedge clock) begin
      repair85_check((_GEN_4), "Assertion failed: 'A' channel carries AcquireBlock type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_4), "Assertion failed: 'A' channel carries AcquireBlock from a client which does not support Probe (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_4 & (&(io_in_a_bits_source[9:8]))), "Assertion failed: 'A' channel AcquireBlock carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_4 & ~(&io_in_a_bits_size)), "Assertion failed: 'A' channel AcquireBlock smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_4 & (|_GEN_3)), "Assertion failed: 'A' channel AcquireBlock address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_4 & _GEN_5), "Assertion failed: 'A' channel AcquireBlock carries invalid grow param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_4 & _GEN_6), "Assertion failed: 'A' channel AcquireBlock contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_4 & io_in_a_bits_corrupt), "Assertion failed: 'A' channel AcquireBlock is corrupt (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_7), "Assertion failed: 'A' channel carries AcquirePerm type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_7), "Assertion failed: 'A' channel carries AcquirePerm from a client which does not support Probe (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_7 & (&(io_in_a_bits_source[9:8]))), "Assertion failed: 'A' channel AcquirePerm carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_7 & ~(&io_in_a_bits_size)), "Assertion failed: 'A' channel AcquirePerm smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_7 & (|_GEN_3)), "Assertion failed: 'A' channel AcquirePerm address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_7 & _GEN_5), "Assertion failed: 'A' channel AcquirePerm carries invalid grow param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_7 & ~(|io_in_a_bits_param)), "Assertion failed: 'A' channel AcquirePerm requests NtoB (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_7 & _GEN_6), "Assertion failed: 'A' channel AcquirePerm contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_7 & io_in_a_bits_corrupt), "Assertion failed: 'A' channel AcquirePerm is corrupt (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & ~_GEN_8), "Assertion failed: 'A' channel carries Get type which master claims it can't emit (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & _GEN_10), "Assertion failed: 'A' channel carries Get type which slave claims it can't support (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & (&(io_in_a_bits_source[9:8]))), "Assertion failed: 'A' channel Get carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & (|_GEN_3)), "Assertion failed: 'A' channel Get address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & (|io_in_a_bits_param)), "Assertion failed: 'A' channel Get carries invalid param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & _GEN_11), "Assertion failed: 'A' channel Get contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_9 & io_in_a_bits_corrupt), "Assertion failed: 'A' channel Get is corrupt (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_13 & ~_GEN_12), "Assertion failed: 'A' channel carries PutFull type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_13 & (&(io_in_a_bits_source[9:8]))), "Assertion failed: 'A' channel PutFull carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_13 & (|_GEN_3)), "Assertion failed: 'A' channel PutFull address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_13 & (|io_in_a_bits_param)), "Assertion failed: 'A' channel PutFull carries invalid param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_13 & _GEN_11), "Assertion failed: 'A' channel PutFull contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_14 & ~_GEN_12), "Assertion failed: 'A' channel carries PutPartial type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_14 & (&(io_in_a_bits_source[9:8]))), "Assertion failed: 'A' channel PutPartial carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_14 & (|_GEN_3)), "Assertion failed: 'A' channel PutPartial address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_14 & (|io_in_a_bits_param)), "Assertion failed: 'A' channel PutPartial carries invalid param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_14 & (|(io_in_a_bits_mask & ~mask))), "Assertion failed: 'A' channel PutPartial contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_15), "Assertion failed: 'A' channel carries Arithmetic type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_15 & (&(io_in_a_bits_source[9:8]))), "Assertion failed: 'A' channel Arithmetic carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_15 & (|_GEN_3)), "Assertion failed: 'A' channel Arithmetic address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_15 & io_in_a_bits_param > 3'h4), "Assertion failed: 'A' channel Arithmetic carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_15 & _GEN_11), "Assertion failed: 'A' channel Arithmetic contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_16), "Assertion failed: 'A' channel carries Logical type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_16 & (&(io_in_a_bits_source[9:8]))), "Assertion failed: 'A' channel Logical carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_16 & (|_GEN_3)), "Assertion failed: 'A' channel Logical address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_16 & io_in_a_bits_param[2]), "Assertion failed: 'A' channel Logical carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_16 & _GEN_11), "Assertion failed: 'A' channel Logical contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_17), "Assertion failed: 'A' channel carries Hint type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_17 & (&(io_in_a_bits_source[9:8]))), "Assertion failed: 'A' channel Hint carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_17 & (|_GEN_3)), "Assertion failed: 'A' channel Hint address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_17 & (|(io_in_a_bits_param[2:1]))), "Assertion failed: 'A' channel Hint carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_17 & _GEN_11), "Assertion failed: 'A' channel Hint contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_17 & io_in_a_bits_corrupt), "Assertion failed: 'A' channel Hint is corrupt (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((io_in_d_valid & ~reset & (&io_in_d_bits_opcode)), "Assertion failed: 'D' channel has invalid opcode (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_18 & (&(io_in_d_bits_source[9:8]))), "Assertion failed: 'D' channel ReleaseAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_18 & _GEN_19), "Assertion failed: 'D' channel ReleaseAck smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_20 & (&(io_in_d_bits_source[9:8]))), "Assertion failed: 'D' channel Grant carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_20), "Assertion failed: 'D' channel Grant carries invalid sink ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_20 & _GEN_19), "Assertion failed: 'D' channel Grant smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_21 & (&(io_in_d_bits_source[9:8]))), "Assertion failed: 'D' channel GrantData carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_21), "Assertion failed: 'D' channel GrantData carries invalid sink ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_21 & _GEN_19), "Assertion failed: 'D' channel GrantData smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h0, reset) & (&(io_in_d_bits_source[9:8]))), "Assertion failed: 'D' channel AccessAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h1, reset) & (&(io_in_d_bits_source[9:8]))), "Assertion failed: 'D' channel AccessAckData carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h2, reset) & (&(io_in_d_bits_source[9:8]))), "Assertion failed: 'D' channel HintAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_22 & io_in_a_bits_opcode != opcode), "Assertion failed: 'A' channel opcode changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_22 & io_in_a_bits_param != param), "Assertion failed: 'A' channel param changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_22 & io_in_a_bits_size != size), "Assertion failed: 'A' channel size changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_22 & io_in_a_bits_source != source), "Assertion failed: 'A' channel source changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_22 & io_in_a_bits_address != address), "Assertion failed: 'A' channel address changed with multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_23 & io_in_d_bits_opcode != opcode_1), "Assertion failed: 'D' channel opcode changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_23 & io_in_d_bits_size != size_1), "Assertion failed: 'D' channel size changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_23 & io_in_d_bits_source != source_1), "Assertion failed: 'D' channel source changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_1 & ~reset & _GEN_31[0]), "Assertion failed: 'A' channel re-used a source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_25 & ~reset & ~(_GEN_32[0] | same_cycle_resp)), "Assertion failed: 'D' channel acknowledged for nothing inflight (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_27 & ~(io_in_d_bits_opcode == casez_tmp | io_in_d_bits_opcode == casez_tmp_0)), "Assertion failed: 'D' channel contains improper opcode response (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_27 & io_in_a_bits_size != io_in_d_bits_size), "Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_28 & ~(io_in_d_bits_opcode == casez_tmp_1 | io_in_d_bits_opcode == casez_tmp_2)), "Assertion failed: 'D' channel contains improper opcode response (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_28 & _GEN_29 != {1'h0, _a_size_lookup_T_1[3:1]}), "Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_24 & ~repair85_release_initial & io_in_a_valid & io_in_a_bits_source == io_in_d_bits_source & ~d_release_ack & ~reset & ~(~io_in_d_ready | io_in_a_ready)), "Assertion failed: ready check\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((~reset & ~(a_set_wo_ready != (_GEN_25 ? _d_clr_wo_ready_T[767:0] : 768'h0) | a_set_wo_ready == 768'h0)), "Assertion failed: 'A' and 'D' concurrent, despite minlatency 1 (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((~reset & ~(inflight == 768'h0 | _plusarg_reader_out == 32'h0 | watchdog < _plusarg_reader_out)), "Assertion failed: TileLink timeout expired (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
      repair85_check((_GEN_30 & ~(_GEN_33[0])), "Assertion failed: 'D' channel acknowledged for nothing inflight (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((_GEN_30 & _GEN_29 != {1'h0, _c_size_lookup_T_1[3:1]}), "Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
      repair85_check((~reset & ~({768{repair85_release_initial}} == 768'h0 | _plusarg_reader_1_out == 32'h0 | watchdog_1 < _plusarg_reader_1_out)), "Assertion failed: TileLink timeout expired (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
    end // always @(posedge)
    `else
    always @(posedge clock) begin
      if (_GEN_4) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquireBlock type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquireBlock from a client which does not support Probe (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_4 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_4 & ~(&io_in_a_bits_size)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_4 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_4 & _GEN_5) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock carries invalid grow param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_4 & _GEN_6) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_4 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock is corrupt (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquirePerm type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquirePerm from a client which does not support Probe (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & ~(&io_in_a_bits_size)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & _GEN_5) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm carries invalid grow param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & ~(|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm requests NtoB (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & _GEN_6) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm is corrupt (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & ~_GEN_8) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Get type which master claims it can't emit (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & _GEN_10) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Get type which slave claims it can't support (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & (|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get carries invalid param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & _GEN_11) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get is corrupt (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_13 & ~_GEN_12) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries PutFull type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_13 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_13 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_13 & (|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull carries invalid param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_13 & _GEN_11) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & ~_GEN_12) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries PutPartial type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & (|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial carries invalid param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & (|(io_in_a_bits_mask & ~mask))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Arithmetic type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & io_in_a_bits_param > 3'h4) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & _GEN_11) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Logical type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & io_in_a_bits_param[2]) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & _GEN_11) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Hint type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & (|(io_in_a_bits_param[2:1]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & _GEN_11) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint is corrupt (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (io_in_d_valid & ~reset & (&io_in_d_bits_opcode)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel has invalid opcode (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & (&(io_in_d_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & _GEN_19) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseAck smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_20 & (&(io_in_d_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_20) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant carries invalid sink ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_20 & _GEN_19) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & (&(io_in_d_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData carries invalid sink ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & _GEN_19) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h0, reset) & (&(io_in_d_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h1, reset) & (&(io_in_d_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAckData carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h2, reset) & (&(io_in_d_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel HintAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_22 & io_in_a_bits_opcode != opcode) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel opcode changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_22 & io_in_a_bits_param != param) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel param changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_22 & io_in_a_bits_size != size) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel size changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_22 & io_in_a_bits_source != source) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel source changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_22 & io_in_a_bits_address != address) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel address changed with multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & io_in_d_bits_opcode != opcode_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel opcode changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & io_in_d_bits_size != size_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel size changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & io_in_d_bits_source != source_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel source changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_1 & ~reset & _GEN_31[0]) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel re-used a source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_25 & ~reset & ~(_GEN_32[0] | same_cycle_resp)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel acknowledged for nothing inflight (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_27 & ~(io_in_d_bits_opcode == casez_tmp | io_in_d_bits_opcode == casez_tmp_0)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper opcode response (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_27 & io_in_a_bits_size != io_in_d_bits_size) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & ~(io_in_d_bits_opcode == casez_tmp_1 | io_in_d_bits_opcode == casez_tmp_2)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper opcode response (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & _GEN_29 != {1'h0, _a_size_lookup_T_1[3:1]}) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_24 & ~repair85_release_initial & io_in_a_valid & io_in_a_bits_source == io_in_d_bits_source & ~d_release_ack & ~reset & ~(~io_in_d_ready | io_in_a_ready)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: ready check\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (~reset & ~(a_set_wo_ready != (_GEN_25 ? _d_clr_wo_ready_T[767:0] : 768'h0) | a_set_wo_ready == 768'h0)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' and 'D' concurrent, despite minlatency 1 (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (~reset & ~(inflight == 768'h0 | _plusarg_reader_out == 32'h0 | watchdog < _plusarg_reader_out)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: TileLink timeout expired (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_30 & ~(_GEN_33[0])) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel acknowledged for nothing inflight (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_30 & _GEN_29 != {1'h0, _c_size_lookup_T_1[3:1]}) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (~reset & ~({768{repair85_release_initial}} == 768'h0 | _plusarg_reader_1_out == 32'h0 | watchdog_1 < _plusarg_reader_1_out)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: TileLink timeout expired (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
    end // always @(posedge)
    `endif
    `else
    always @(posedge clock) begin
      if (_GEN_4) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquireBlock type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquireBlock from a client which does not support Probe (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_4 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_4 & ~(&io_in_a_bits_size)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_4 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_4 & _GEN_5) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock carries invalid grow param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_4 & _GEN_6) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_4 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquireBlock is corrupt (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquirePerm type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries AcquirePerm from a client which does not support Probe (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & ~(&io_in_a_bits_size)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & _GEN_5) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm carries invalid grow param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & ~(|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm requests NtoB (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & _GEN_6) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_7 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel AcquirePerm is corrupt (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & ~_GEN_8) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Get type which master claims it can't emit (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & _GEN_10) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Get type which slave claims it can't support (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & (|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get carries invalid param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & _GEN_11) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_9 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Get is corrupt (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_13 & ~_GEN_12) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries PutFull type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_13 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_13 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_13 & (|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull carries invalid param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_13 & _GEN_11) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutFull contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & ~_GEN_12) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries PutPartial type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & (|io_in_a_bits_param)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial carries invalid param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_14 & (|(io_in_a_bits_mask & ~mask))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel PutPartial contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Arithmetic type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & io_in_a_bits_param > 3'h4) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_15 & _GEN_11) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Arithmetic contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Logical type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & io_in_a_bits_param[2]) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_16 & _GEN_11) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Logical contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel carries Hint type which is unexpected using diplomatic parameters (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & (&(io_in_a_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & (|_GEN_3)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint address not aligned to size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & (|(io_in_a_bits_param[2:1]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint carries invalid opcode param (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & _GEN_11) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint contains invalid mask (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_17 & io_in_a_bits_corrupt) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel Hint is corrupt (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (io_in_d_valid & ~reset & (&io_in_d_bits_opcode)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel has invalid opcode (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & (&(io_in_d_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_18 & _GEN_19) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel ReleaseAck smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_20 & (&(io_in_d_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_20) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant carries invalid sink ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_20 & _GEN_19) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel Grant smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & (&(io_in_d_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData carries invalid sink ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_21 & _GEN_19) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel GrantData smaller than a beat (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h0, reset) & (&(io_in_d_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h1, reset) & (&(io_in_d_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel AccessAckData carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (repair85_message_selected(io_in_d_valid, io_in_d_bits_opcode, 3'h2, reset) & (&(io_in_d_bits_source[9:8]))) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel HintAck carries invalid source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_22 & io_in_a_bits_opcode != opcode) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel opcode changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_22 & io_in_a_bits_param != param) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel param changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_22 & io_in_a_bits_size != size) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel size changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_22 & io_in_a_bits_source != source) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel source changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_22 & io_in_a_bits_address != address) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel address changed with multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & io_in_d_bits_opcode != opcode_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel opcode changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & io_in_d_bits_size != size_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel size changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_23 & io_in_d_bits_source != source_1) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel source changed within multibeat operation (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_1 & ~reset & _GEN_31[0]) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' channel re-used a source ID (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_25 & ~reset & ~(_GEN_32[0] | same_cycle_resp)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel acknowledged for nothing inflight (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_27 & ~(io_in_d_bits_opcode == casez_tmp | io_in_d_bits_opcode == casez_tmp_0)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper opcode response (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_27 & io_in_a_bits_size != io_in_d_bits_size) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & ~(io_in_d_bits_opcode == casez_tmp_1 | io_in_d_bits_opcode == casez_tmp_2)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper opcode response (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_28 & _GEN_29 != {1'h0, _a_size_lookup_T_1[3:1]}) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_24 & ~repair85_release_initial & io_in_a_valid & io_in_a_bits_source == io_in_d_bits_source & ~d_release_ack & ~reset & ~(~io_in_d_ready | io_in_a_ready)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: ready check\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (~reset & ~(a_set_wo_ready != (_GEN_25 ? _d_clr_wo_ready_T[767:0] : 768'h0) | a_set_wo_ready == 768'h0)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'A' and 'D' concurrent, despite minlatency 1 (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (~reset & ~(inflight == 768'h0 | _plusarg_reader_out == 32'h0 | watchdog < _plusarg_reader_out)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: TileLink timeout expired (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_30 & ~(_GEN_33[0])) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel acknowledged for nothing inflight (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (_GEN_30 & _GEN_29 != {1'h0, _c_size_lookup_T_1[3:1]}) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: 'D' channel contains improper response size (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:49 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
      if (~reset & ~({768{repair85_release_initial}} == 768'h0 | _plusarg_reader_1_out == 32'h0 | watchdog_1 < _plusarg_reader_1_out)) begin
        `ifndef REPAIR85_DEFAULT_ASSERT_VERBOSE
        if (`ASSERT_VERBOSE_COND_)
        `endif
          $error("Assertion failed: TileLink timeout expired (connected at generators/rocket-chip/src/main/scala/devices/tilelink/Plic.scala:364:15)\n    at Monitor.scala:42 assert(cond, message)\n");
        `ifndef REPAIR85_DEFAULT_STOP
        if (`STOP_COND_)
        `endif
          $fatal;
      end
    end // always @(posedge)
    `endif
  `endif // not def SYNTHESIS
  wire [11:0] _GEN_34 = {io_in_d_bits_source, 2'h0};
  wire [767:0] _d_clr_T = 1024'h1 << _GEN_2;
  wire [767:0] _a_set_T = 1024'h1 << _GEN_0;
  wire [3071:0] _d_opcodes_clr_T_5 = 8207'hF << _GEN_34;
  wire [3071:0] _a_opcodes_set_T_1 = {8191'h0, _GEN_1 ? {io_in_a_bits_opcode, 1'h1} : 4'h0} << {8183'h0, io_in_a_bits_source, 2'h0};
  wire [3071:0] _d_sizes_clr_T_5 = 8207'hF << _GEN_34;
  wire [2304:0] repair85_size_mask = repair85_pack_size_mask({8191'h0, _GEN_1 ? {io_in_a_bits_size, 1'h1} : 3'h0} << {8182'h0, io_in_a_bits_source, 2'h0});


  wire          d_first_done = io_in_d_ready & io_in_d_valid;
  wire          _GEN_35 = repair85_first_beat(d_first_done,repair85_release_initial) & ~d_release_ack;

  always @(posedge clock) begin
    if (reset) begin

      inflight <= 768'h0;
      inflight_opcodes <= 3072'h0;
      inflight_sizes <= 3072'h0;

      watchdog <= 32'h0;
      repair85_release_initial <= 1'b0;

      watchdog_1 <= 32'h0;
    end
    else begin

      inflight <= (inflight | (_GEN_1 ? _a_set_T[767:0] : 768'h0)) & ~(_GEN_35 ? _d_clr_T[767:0] : 768'h0);
      inflight_opcodes <= (inflight_opcodes | (_GEN_1 ? _a_opcodes_set_T_1[3071:0] : 3072'h0)) & ~(_GEN_35 ? _d_opcodes_clr_T_5[3071:0] : 3072'h0);
      inflight_sizes <= (inflight_sizes | (_GEN_1 ? repair85_expand_size_mask(repair85_size_mask) : 3072'h0)) & ~(_GEN_35 ? _d_sizes_clr_T_5[3071:0] : 3072'h0);

      if (a_first_done | d_first_done)
        watchdog <= 32'h0;
      else
        watchdog <= watchdog + 32'h1;

      if (d_first_done)
        watchdog_1 <= 32'h0;
      else
        watchdog_1 <= watchdog_1 + 32'h1;
    end
    if (repair85_first_beat(a_first_done,repair85_release_initial)) begin
      opcode <= io_in_a_bits_opcode;
      param <= io_in_a_bits_param;
      size <= io_in_a_bits_size;
      source <= io_in_a_bits_source;
      address <= io_in_a_bits_address;
    end
    if (repair85_first_beat(d_first_done,repair85_release_initial)) begin
      opcode_1 <= io_in_d_bits_opcode;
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
  plusarg_reader #(
    .DEFAULT(0),
    .FORMAT("tilelink_timeout=%d"),
    .WIDTH(32)
  ) plusarg_reader_1 (
    .out (_plusarg_reader_1_out)
  );
endmodule

