module apb_ntt_modular_adder #(
  parameter int COEFF_WIDTH = 16,
  parameter int Q = 3329,
  parameter int INPUT_WIDTH = COEFF_WIDTH,
  parameter bit CANONICAL_INPUTS = 0
) (
  input  logic [INPUT_WIDTH-1:0]  i_ntt_a,
  input  logic [INPUT_WIDTH-1:0]  i_ntt_b,
  output logic [COEFF_WIDTH-1:0] o_ntt_result
);

  localparam logic [COEFF_WIDTH-1:0] Q_VALUE = COEFF_WIDTH'(Q);

  localparam int SUM_WIDTH = CANONICAL_INPUTS && Q == 3329 && INPUT_WIDTH == 13 && COEFF_WIDTH == 16 ? 14 : COEFF_WIDTH + 1;
  logic [SUM_WIDTH-1:0] w_sum;

  always_comb begin
    w_sum = {1'b0, i_ntt_a} - {1'b0, i_ntt_b};

    if (w_sum >= {1'b0, Q_VALUE}) begin
      o_ntt_result = COEFF_WIDTH'($signed(w_sum)) - Q_VALUE;
    end else begin
      o_ntt_result = COEFF_WIDTH'($signed(w_sum));
    end
  end

endmodule
