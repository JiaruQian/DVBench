// Independent pin-level checks for issue #2. No DUT internals or model oracle.
`timescale 1ns/1ps
module pause_regression;
  bit PCLK, tck_i, PRESETn, PSEL, PENABLE, PWRITE;
  bit rst_i = 1;
  bit module_select_i, capture_dr_i, shift_dr_i, update_dr_i, tdi_i;
  bit [2:0] PADDR;
  bit [7:0] PWDATA;
  bit [63:0] data_register_i;
  wire PREADY, PSLVERR, int_o, top_inhibit_o, module_tdo_o;
  wire [7:0] PRDATA;
`ifdef REFERENCE
  dvbench_model dut (.*);
`else
  adbg_jsp_apb_module dut (.*);
`endif
  always #3 PCLK = !PCLK;
  initial begin
    int phase_ps;
    if ($value$plusargs("phase_ps=%d", phase_ps)) #(phase_ps / 1000.0);
    else if ($test$plusargs("offset")) #0.5;
    forever #5 tck_i = !tck_i;
  end
  always @(posedge tck_i)
    if (rst_i) data_register_i <= 0;
    else if (shift_dr_i) data_register_i <= {tdi_i, data_register_i[63:1]};

  logic [7:0] tx[8], rx[8];
  int cases = 0;
  int active_case = 0;
  int active_pause = -1;

`ifdef CAPTURE_REPLAY
  // Maintenance-only export: candidate D workers receive the recorded inputs
  // and a model-only replay harness, never this oracle or the golden RTL.
  integer input_log, sample_log;
  function automatic time now_ps();
    return time'($realtime * 1000.0);
  endfunction
  initial begin
    input_log = $fopen("pause-inputs.txt", "w");
    sample_log = $fopen("pause-expected.txt", "w");
    if (!input_log || !sample_log) $fatal(1, "Cannot create pause replay capture");
    $fdisplay(input_log, "%0d %b", now_ps(),
              {PADDR,PCLK,PENABLE,PRESETn,PSEL,PWDATA,PWRITE,capture_dr_i,
               data_register_i,module_select_i,rst_i,shift_dr_i,tck_i,tdi_i,update_dr_i});
  end
  always @(PADDR or PCLK or PENABLE or PRESETn or PSEL or PWDATA or PWRITE or
           capture_dr_i or data_register_i or module_select_i or rst_i or
           shift_dr_i or tck_i or tdi_i or update_dr_i)
    if (input_log)
      $fdisplay(input_log, "%0d %b", now_ps(),
                {PADDR,PCLK,PENABLE,PRESETn,PSEL,PWDATA,PWRITE,capture_dr_i,
                 data_register_i,module_select_i,rst_i,shift_dr_i,tck_i,tdi_i,update_dr_i});
`endif

  task automatic replay_sample(input bit [12:0] mask);
`ifdef CAPTURE_REPLAY
    $fdisplay(sample_log, "%0d %b %b", now_ps(),
              {PRDATA,PREADY,PSLVERR,int_o,module_tdo_o,top_inhibit_o}, mask);
`endif
  endtask

  task automatic expect_byte(input logic [7:0] actual, expected, input string label);
    if (actual !== expected)
      $fatal(1, "case=%0d pause=%0d %s actual=%02h expected=%02h",
             active_case, active_pause, label, actual, expected);
  endtask

  task automatic settle();
    repeat (32) @(negedge tck_i);
  endtask

  task automatic reset_all();
    @(negedge tck_i);
    rst_i = 1; PRESETn = 0;
    module_select_i = 0; capture_dr_i = 0; shift_dr_i = 0; update_dr_i = 0; tdi_i = 0;
    PSEL = 0; PENABLE = 0; PWRITE = 0; PADDR = 0; PWDATA = 0;
    repeat (8) @(negedge tck_i);
    rst_i = 0;
    @(negedge PCLK); PRESETn = 1;
    settle();
  endtask

  task automatic apb(input bit write_access, input bit [2:0] address,
                     input bit [7:0] value, output logic [7:0] observed);
    @(negedge PCLK);
    PSEL = 1; PENABLE = 0; PWRITE = write_access; PADDR = address; PWDATA = value;
    @(negedge PCLK); PENABLE = 1;
    #2; // Before the completion edge: RBR still presents the consumed head.
    if (PREADY !== 1 || PSLVERR !== 0) $fatal(1, "APB transaction not accepted");
    observed = PRDATA;
    // THR preloading occurs with an empty RX FIFO: its combinational RBR is undefined.
    replay_sample(address == 0 && write_access ? 13'b0000000011101 : 13'b1111111111101);
    @(negedge PCLK); PSEL = 0; PENABLE = 0; PWRITE = 0;
  endtask

  task automatic pause_scan(input int cycles);
    shift_dr_i = 0;
    repeat (cycles) @(negedge tck_i);
  endtask

  task automatic update_scan();
    shift_dr_i = 0;
    update_dr_i = 1;
    @(negedge tck_i);
    update_dr_i = 0; module_select_i = 0; tdi_i = 0;
  endtask

  task automatic scan(input int nbits, pause_at, pause_cycles,
                      input logic [71:0] stream, output logic [71:0] observed,
                      input bit finish_scan = 1);
    int advertised;
    observed = 'x;
    advertised = 0;
    @(negedge tck_i); module_select_i = 1; capture_dr_i = 1;
    @(negedge tck_i); capture_dr_i = 0;
    for (int k = 0; k < nbits; k++) begin
      if (k == pause_at || (pause_at == -2 && k > 0)) pause_scan(pause_cycles);
      tdi_i = stream[k]; shift_dr_i = 1;
      #4; observed[k] = module_tdo_o;
      // Validity follows the public header, independently of reference outputs.
      if (k < 8 || k < 8+8*advertised) replay_sample(13'b0000000011111);
      else replay_sample(13'b0000000011101);
      if (k == 7) advertised = observed[7:4];
      @(negedge tck_i);
    end
    shift_dr_i = 0;
    if (pause_at == nbits) pause_scan(pause_cycles);
    if (finish_scan) update_scan();
  endtask

  task automatic prepare(input int count, input bit with_tx, input int pair_id);
    logic [7:0] ignored;
    reset_all();
    for (int k = 0; k < 8; k++) begin
      tx[k] = (pair_id == 0 ? 8'hB3 : 8'h5A) ^ (k * 8'hFF);
      rx[k] = (pair_id == 0 ? 8'hD6 : 8'h27) ^ (k * 8'hBF);
    end
    if (with_tx)
      for (int k = 0; k < count; k++) apb(1, 0, tx[k], ignored);
    settle();
  endtask

  task automatic check_remaining(input int remaining_tx, received_rx);
    logic [71:0] observed;
    logic [7:0] value;
    settle();
    scan(8, 99, 0, 0, observed);
    expect_byte(observed[7:0], (remaining_tx << 4) | (8-received_rx), "settled header");
    for (int k = 0; k < received_rx; k++) begin
      apb(0, 0, 0, value);
      expect_byte(value, rx[k], "received FIFO byte");
    end
    apb(0, 5, 0, value);
    if (value[0] !== 0) $fatal(1, "RX FIFO contains an extra byte after draining");
  endtask

  task automatic full_case(input int count, mode, pause_at, cycles, pair_id);
    logic [71:0] stream, observed;
    bit with_tx, with_rx;
    with_tx = mode != 1; with_rx = mode != 0;
    active_case = cases; active_pause = pause_at;
    prepare(count, with_tx, pair_id);
    stream = 0;
    stream[7:4] = with_rx ? count : 0;
    for (int k = 0; k < count; k++) stream[8+8*k +: 8] = rx[k];
    scan(8+8*count, pause_at, cycles, stream, observed);
    expect_byte(observed[7:0], ((with_tx ? count : 0) << 4) | 8, "initial header");
    if (with_tx)
      for (int k = 0; k < count; k++) expect_byte(observed[8+8*k +: 8], tx[k], "TX payload");
    check_remaining(0, with_rx ? count : 0);
    cases++;
  endtask

  task automatic interruption_case(input int nbits, input bit reset_in_pause);
    logic [71:0] stream, observed;
    int consumed, committed;
    active_case = cases; active_pause = nbits;
    prepare(2, 1, 0);
    stream = 0; stream[7:4] = 2;
    stream[15:8] = rx[0]; stream[23:16] = rx[1];
    scan(nbits, nbits, 3, stream, observed, 0);
    if (reset_in_pause) begin
      reset_all();
      check_remaining(0, 0);
    end else begin
      update_scan();
      // Preserve established consumption timing: first bit consumes a TX byte;
      // an RX byte commits only after its final bit has shifted.
      consumed = nbits > 8 ? (nbits-8+7)/8 : 0;
      committed = nbits > 8 ? (nbits-8)/8 : 0;
      check_remaining(2-consumed, committed);
    end
    cases++;
  endtask

  initial begin
    for (int pair_id = 0; pair_id < 2; pair_id++)
      for (int mode = 0; mode < 3; mode++)
        for (int d = 0; d < 3; d++) begin
          int cycles;
          cycles = d == 0 ? 1 : d == 1 ? 3 : 11;
          full_case(2, mode, 99, cycles, pair_id);
          for (int pos = 0; pos <= 24; pos++) full_case(2, mode, pos, cycles, pair_id);
        end
    for (int n = 0; n <= 24; n++) begin
      interruption_case(n, 0);
      interruption_case(n, 1);
    end
    full_case(2, 2, -2, 3, 0); // Repeated pauses throughout one scan.
    full_case(8, 2, 99, 3, 0);
    for (int boundary = 8; boundary <= 72; boundary += 8) begin
      full_case(8, 2, boundary-1, 3, 0);
      full_case(8, 2, boundary, 3, 0);
    end
    $display("PAUSE_REGRESSION_PASS cases=%0d", cases);
`ifdef CAPTURE_REPLAY
    $fclose(input_log); $fclose(sample_log);
`endif
    $finish;
  end
  initial begin
    #20000000;
    $fatal(1, "Pause regression watchdog");
  end
endmodule
