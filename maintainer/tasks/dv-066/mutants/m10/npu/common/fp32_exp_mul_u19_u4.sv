`timescale 1ns/1ps
`default_nettype none

// 19x4 unsigned multiplier: first computes four small products of at most 5x4, then combines them using 14/13-bit adders.
// None of the three register stages has control state; result validity is uniformly qualified by the upper-level valid pipeline.
module fp32_exp_mul_u19_u4 (
    input  logic        clk_i,
    input  logic [18:0] multiplicand_i,
    input  logic [3:0]  multiplier_i,
    output logic [22:0] product_o
);

    logic [8:0] partial0_comb;
    logic [8:0] partial1_comb;
    logic [8:0] partial2_comb;
    logic [7:0] partial3_comb;
    logic [8:0] partial0_s1_q;
    logic [8:0] partial1_s1_q;
    logic [8:0] partial2_s1_q;
    logic [7:0] partial3_s1_q;
    logic [13:0] low_pair_comb;
    logic [12:0] high_pair_comb;
    logic [13:0] low_pair_s2_q;
    logic [12:0] high_pair_s2_q;
    logic [12:0] upper_product_comb;

    always_comb begin
        partial0_comb = 9'(multiplicand_i[4:0] * multiplier_i);
        partial1_comb = 9'(multiplicand_i[9:5] * multiplier_i);
        partial2_comb = 9'(multiplicand_i[14:10] * multiplier_i);
        partial3_comb = 8'(multiplicand_i[18:15] * multiplier_i);
    end

    always_ff @(posedge clk_i) begin
        partial0_s1_q <= partial0_comb;
        partial1_s1_q <= partial1_comb;
        partial2_s1_q <= partial2_comb;
        partial3_s1_q <= partial3_comb;
    end

    sigmoid_adder_w14_a3e00_b1f_c0 u_low_pair_adder (
        .a_i({partial0_s1_q[8], partial0_s1_q[7], partial0_s1_q[6], partial0_s1_q[5], partial0_s1_q[4], partial0_s1_q[3], partial0_s1_q[2], partial0_s1_q[1], partial0_s1_q[0]}),
        .b_i({partial1_s1_q[8], partial1_s1_q[7], partial1_s1_q[6], partial1_s1_q[5], partial1_s1_q[4], partial1_s1_q[3], partial1_s1_q[2], partial1_s1_q[1], partial1_s1_q[0]}),
        .sum_o(low_pair_comb)
    );

    sigmoid_adder_w13_a1e00_b1f_c0 u_high_pair_adder (
        .a_i({partial2_s1_q[8], partial2_s1_q[7], partial2_s1_q[6], partial2_s1_q[5], partial2_s1_q[4], partial2_s1_q[3], partial2_s1_q[2], partial2_s1_q[1], partial2_s1_q[0]}),
        .b_i({partial3_s1_q[7], partial3_s1_q[6], partial3_s1_q[5], partial3_s1_q[4], partial3_s1_q[3], partial3_s1_q[2], partial3_s1_q[1], partial3_s1_q[0]}),
        .sum_o(high_pair_comb)
    );

    always_ff @(posedge clk_i) begin
        low_pair_s2_q <= low_pair_comb;
        high_pair_s2_q <= high_pair_comb;
    end

    // The high chunk starts at bit10, so only a 13-bit addition is needed here, and the low 10 bits can be concatenated directly.
    sigmoid_adder_w13_a0_b1ff0_c0 u_upper_product_adder (
        .a_i({high_pair_s2_q[12], high_pair_s2_q[11], high_pair_s2_q[10], high_pair_s2_q[9], high_pair_s2_q[8], high_pair_s2_q[7], high_pair_s2_q[6], high_pair_s2_q[5], high_pair_s2_q[4], high_pair_s2_q[3], high_pair_s2_q[2], high_pair_s2_q[1], high_pair_s2_q[0]}),
        .b_i({low_pair_s2_q[13], low_pair_s2_q[12], low_pair_s2_q[11], low_pair_s2_q[10]}),
        .sum_o(upper_product_comb)
    );

    always_ff @(posedge clk_i) begin
        product_o <= {upper_product_comb, low_pair_s2_q[9:0]};
    end

endmodule

`default_nettype wire
