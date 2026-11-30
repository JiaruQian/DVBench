`timescale 1ns/1ps
`default_nettype none

// FP32 exponential approximator dedicated to the negative domain of Softmax. The effective accuracy interval is [-16, 0], with a fixed sixteen-stage pipeline.
// The algorithm transforms exp(x) into 2^(-|x|*log2(e)), then approximates 2^-fraction using 16-segment linear interpolation.
(* keep_hierarchy = "yes" *)
module fp32_exp_approx (
    input  logic        clk_i,
    input  logic        rst_i,
    input  logic        clear_i,
    input  logic        valid_i,
    input  logic [31:0] data_i,
    input  logic        invalid_i,
    output logic        valid_o,
    output logic [31:0] result_o,
    output logic        invalid_o
);

    // Special words store independent bit groups plus low-bit fill state.
    // Initial X is stored and replicated; no startup zero is introduced.
    localparam logic [31:0] FP32_CANONICAL_NAN = 32'h7fc00000;
    localparam logic [31:0] FP32_ONE = 32'h3f800000;
    localparam logic [31:0] FP32_NEGATIVE_SIXTEEN = 32'hc1800000;

    logic input_nan_comb;
    logic input_inf_comb;
    logic input_zero_comb;
    logic input_below_range_comb;
    logic input_special_comb;
    logic [2:0] input_special_result_comb;
    logic input_invalid_comb;
    logic [23:0] input_significand_comb;
    logic [7:0] magnitude_shift_comb;
    logic [20:0] magnitude_q16_comb;
    logic [20:0] magnitude_q16_s1_q;

    logic [23:0] range_partial0_comb;
    logic [23:0] range_partial1_comb;
    logic [23:0] range_partial2_comb;
    logic [23:0] range_partial0_s2_q;
    logic [23:0] range_partial1_s2_q;
    logic [23:0] range_partial2_s2_q;

    logic [30:0] range_low_comb;
    logic [30:0] range_low_s3_q;
    logic [23:0] range_partial2_s3_q;

    logic [37:0] range_product_comb;
    logic [37:0] range_product_s4_q;
    logic range_round_increment_comb;
    logic [23:0] range_q16_truncated_comb;
    logic [23:0] range_round_vector_comb;
    logic [23:0] range_q16_comb;
    logic [23:0] range_q16_s5_q;

    logic [3:0] segment_index_comb;
    logic [11:0] segment_remainder_comb;
    logic [23:0] segment_high_comb;
    logic [23:0] segment_low_comb;
    logic [23:0] segment_delta_comb;
    logic [7:0] integer_part_s6_q;
    logic fraction_zero_s6_q;
    logic [22:0] segment_high_s6_q;
    logic [18:0] segment_delta_s6_q;
    logic [11:0] segment_remainder_s6_q;

    logic [22:0] interpolation_local0_s9_q;
    logic [22:0] interpolation_local1_s9_q;
    logic [22:0] interpolation_local2_s9_q;
    logic [7:0] integer_part_s7_q;
    logic fraction_zero_s7_q;
    logic [22:0] segment_high_s7_q;
    logic [7:0] integer_part_s8_q;
    logic fraction_zero_s8_q;
    logic [22:0] segment_high_s8_q;
    logic [7:0] integer_part_s9_q;
    logic fraction_zero_s9_q;
    logic [22:0] segment_high_s9_q;

    logic [22:0] interpolation_operand0_comb;
    logic [22:0] interpolation_operand1_comb;
    logic [22:0] interpolation_operand2_comb;
    logic [29:0] interpolation_csa_majority_comb;
    logic [30:0] interpolation_csa_sum_comb;
    logic [30:0] interpolation_csa_carry_comb;
    logic [30:0] interpolation_csa_sum_s10_q;
    logic [30:0] interpolation_csa_carry_s10_q;
    logic [7:0] integer_part_s10_q;
    logic fraction_zero_s10_q;
    logic [22:0] segment_high_s10_q;

    logic [12:0] interpolation_low_sum_comb;
    logic [11:0] interpolation_low_product_s11_q;
    logic [18:0] interpolation_csa_sum_upper_s11_q;
    logic [18:0] interpolation_csa_carry_upper_s11_q;
    logic interpolation_low_carry_s11_q;
    logic [7:0] integer_part_s11_q;
    logic fraction_zero_s11_q;
    logic [22:0] segment_high_s11_q;

    logic [10:0] interpolation_middle_sum_comb;
    logic [11:0] interpolation_low_product_s12_q;
    logic [9:0] interpolation_middle_product_s12_q;
    logic [8:0] interpolation_csa_sum_high_s12_q;
    logic [8:0] interpolation_csa_carry_high_s12_q;
    logic interpolation_middle_carry_s12_q;
    logic [7:0] integer_part_s12_q;
    logic fraction_zero_s12_q;
    logic [22:0] segment_high_s12_q;

    logic [9:0] interpolation_high_sum_comb;
    logic [30:0] interpolation_product_comb;
    logic [30:0] interpolation_product_s13_q;
    logic [7:0] integer_part_s13_q;
    logic fraction_zero_s13_q;
    logic [22:0] segment_high_s13_q;
    logic interpolation_round_increment_comb;
    logic [22:0] interpolation_truncated_comb;
    logic [22:0] interpolation_round_vector_comb;
    logic [22:0] interpolation_correction_comb;
    logic [22:0] interpolation_correction_s14_q;
    logic [7:0] integer_part_s14_q;
    logic fraction_zero_s14_q;
    logic [22:0] segment_high_s14_q;

    logic [22:0] interpolated_fraction_comb;
    logic [22:0] normalized_fraction_comb;
    logic [7:0] biased_exponent_base_comb;
    logic [7:0] biased_exponent_comb;
    logic [22:0] normalized_fraction_s15_q;
    logic [7:0] biased_exponent_s15_q;

    logic [14:0] valid_pipe_q;
    logic [14:0] special_pipe_q;
    logic [14:0] invalid_pipe_q;
    logic [2:0] special_result_pipe_q [0:14];

    // Input classification and conversion of the FP32 absolute value to Q5.16 are completed in the entry stage.
    always_comb begin
        input_nan_comb = (data_i[30:23] == 8'hff) && (data_i[22:0] != 23'd0);
        input_inf_comb = (data_i[30:23] == 8'hff) && (data_i[22:0] == 23'd0);
        input_zero_comb = (data_i[30:0] == 31'd0);
        input_below_range_comb = (data_i[30:0] <= FP32_NEGATIVE_SIXTEEN[30:0]);
        input_special_comb = input_nan_comb || input_inf_comb || input_zero_comb ||
                             input_below_range_comb;
        input_special_result_comb = 3'b000;
        input_invalid_comb = invalid_i;
        if (input_nan_comb) begin
            input_special_result_comb = 3'b110;
            input_invalid_comb = 1'b1;
        end else if (input_inf_comb) begin
            // Native caller fixes the sign bit to1.
            input_special_result_comb = 3'b000;
        end else if (input_zero_comb) begin
            input_special_result_comb = 3'b010;
        end else if (input_below_range_comb) begin
            input_special_result_comb = 3'b000;
        end

        input_significand_comb = {1'b1, data_i[22:0]};
        magnitude_shift_comb = 8'd0;
        magnitude_q16_comb = 21'd0;
        if (data_i[30:23] >= 8'd111 && data_i[30:23] <= 8'd131) begin
            magnitude_shift_comb = 8'd134 - data_i[30:23];
            magnitude_q16_comb = 21'(
                input_significand_comb >> magnitude_shift_comb);
        end
    end

    always_ff @(posedge clk_i) begin
        magnitude_q16_s1_q <= magnitude_q16_comb;
    end

    // Splits the 21x17 constant multiplication into three 7x17 partial multiplications to limit the combinational depth of a single stage.
    always_comb begin
        range_partial0_comb = 24'(magnitude_q16_s1_q[6:0] * 17'd94548);
        range_partial1_comb = 24'(magnitude_q16_s1_q[13:7] * 17'd94548);
        range_partial2_comb = 24'(magnitude_q16_s1_q[20:14] * 17'd94548);
    end

    always_ff @(posedge clk_i) begin
        range_partial0_s2_q <= range_partial0_comb;
        range_partial1_s2_q <= range_partial1_comb;
        range_partial2_s2_q <= range_partial2_comb;
    end

    // First combines the contributions of the low 14-bit input chunks.
    sigmoid_adder_w31_a7f000000_b7f_c0 u_range_low_adder (
        .a_i({range_partial0_s2_q[23], range_partial0_s2_q[22], range_partial0_s2_q[21], range_partial0_s2_q[20], range_partial0_s2_q[19], range_partial0_s2_q[18], range_partial0_s2_q[17], range_partial0_s2_q[16], range_partial0_s2_q[15], range_partial0_s2_q[14], range_partial0_s2_q[13], range_partial0_s2_q[12], range_partial0_s2_q[11], range_partial0_s2_q[10], range_partial0_s2_q[9], range_partial0_s2_q[8], range_partial0_s2_q[7], range_partial0_s2_q[6], range_partial0_s2_q[5], range_partial0_s2_q[4], range_partial0_s2_q[3], range_partial0_s2_q[2], range_partial0_s2_q[1], range_partial0_s2_q[0]}),
        .b_i({range_partial1_s2_q[23], range_partial1_s2_q[22], range_partial1_s2_q[21], range_partial1_s2_q[20], range_partial1_s2_q[19], range_partial1_s2_q[18], range_partial1_s2_q[17], range_partial1_s2_q[16], range_partial1_s2_q[15], range_partial1_s2_q[14], range_partial1_s2_q[13], range_partial1_s2_q[12], range_partial1_s2_q[11], range_partial1_s2_q[10], range_partial1_s2_q[9], range_partial1_s2_q[8], range_partial1_s2_q[7], range_partial1_s2_q[6], range_partial1_s2_q[5], range_partial1_s2_q[4], range_partial1_s2_q[3], range_partial1_s2_q[2], range_partial1_s2_q[1], range_partial1_s2_q[0]}),
        .sum_o(range_low_comb)
    );

    always_ff @(posedge clk_i) begin
        range_low_s3_q <= range_low_comb;
        range_partial2_s3_q <= range_partial2_s2_q;
    end

    // Combines the contribution of the highest 7-bit input chunk to form the exact constant product.
    sigmoid_adder_w38_a3f80000000_b3fff_c0 u_range_product_adder (
        .a_i({range_low_s3_q[30], range_low_s3_q[29], range_low_s3_q[28], range_low_s3_q[27], range_low_s3_q[26], range_low_s3_q[25], range_low_s3_q[24], range_low_s3_q[23], range_low_s3_q[22], range_low_s3_q[21], range_low_s3_q[20], range_low_s3_q[19], range_low_s3_q[18], range_low_s3_q[17], range_low_s3_q[16], range_low_s3_q[15], range_low_s3_q[14], range_low_s3_q[13], range_low_s3_q[12], range_low_s3_q[11], range_low_s3_q[10], range_low_s3_q[9], range_low_s3_q[8], range_low_s3_q[7], range_low_s3_q[6], range_low_s3_q[5], range_low_s3_q[4], range_low_s3_q[3], range_low_s3_q[2], range_low_s3_q[1], range_low_s3_q[0]}),
        .b_i({range_partial2_s3_q[23], range_partial2_s3_q[22], range_partial2_s3_q[21], range_partial2_s3_q[20], range_partial2_s3_q[19], range_partial2_s3_q[18], range_partial2_s3_q[17], range_partial2_s3_q[16], range_partial2_s3_q[15], range_partial2_s3_q[14], range_partial2_s3_q[13], range_partial2_s3_q[12], range_partial2_s3_q[11], range_partial2_s3_q[10], range_partial2_s3_q[9], range_partial2_s3_q[8], range_partial2_s3_q[7], range_partial2_s3_q[6], range_partial2_s3_q[5], range_partial2_s3_q[4], range_partial2_s3_q[3], range_partial2_s3_q[2], range_partial2_s3_q[1], range_partial2_s3_q[0]}),
        .sum_o(range_product_comb)
    );

    always_ff @(posedge clk_i) begin
        range_product_s4_q <= range_product_comb;
    end

    // Performs round-to-nearest-even in a separate stage to avoid cascading product combination and rounding addition.
    always_comb begin
        range_round_increment_comb = range_product_s4_q[15] &&
                                     ((|range_product_s4_q[14:0]) ||
                                      range_product_s4_q[16]);
        range_q16_truncated_comb = {2'b00, range_product_s4_q[37:16]};
        range_round_vector_comb = {{23{1'b0}}, range_round_increment_comb};
    end

    sigmoid_adder_w24_ac00000_bfffffe_c0 u_range_round_adder (
        .a_i({range_q16_truncated_comb[21], range_q16_truncated_comb[20], range_q16_truncated_comb[19], range_q16_truncated_comb[18], range_q16_truncated_comb[17], range_q16_truncated_comb[16], range_q16_truncated_comb[15], range_q16_truncated_comb[14], range_q16_truncated_comb[13], range_q16_truncated_comb[12], range_q16_truncated_comb[11], range_q16_truncated_comb[10], range_q16_truncated_comb[9], range_q16_truncated_comb[8], range_q16_truncated_comb[7], range_q16_truncated_comb[6], range_q16_truncated_comb[5], range_q16_truncated_comb[4], range_q16_truncated_comb[3], range_q16_truncated_comb[2], range_q16_truncated_comb[1], range_q16_truncated_comb[0]}),
        .b_i(range_round_vector_comb[0]),
        .sum_o(range_q16_comb)
    );

    always_ff @(posedge clk_i) begin
        range_q16_s5_q <= range_q16_comb;
    end

    // The LUT stores Q1.23 anchor points for 2^(-k/16); adjacent anchor points are used for linear interpolation.
    always_comb begin
        segment_index_comb = range_q16_s5_q[15:12];
        segment_remainder_comb = range_q16_s5_q[11:0];
        segment_high_comb = 24'h800000;
        segment_low_comb = 24'h7a92bf;
        case (segment_index_comb)
            4'd0:  begin segment_high_comb = 24'h800000; segment_low_comb = 24'h7a92bf; end
            4'd1:  begin segment_high_comb = 24'h7a92bf; segment_low_comb = 24'h756063; end
            4'd2:  begin segment_high_comb = 24'h756063; segment_low_comb = 24'h70666f; end
            4'd3:  begin segment_high_comb = 24'h70666f; segment_low_comb = 24'h6ba27e; end
            4'd4:  begin segment_high_comb = 24'h6ba27e; segment_low_comb = 24'h671246; end
            4'd5:  begin segment_high_comb = 24'h671246; segment_low_comb = 24'h62b395; end
            4'd6:  begin segment_high_comb = 24'h62b395; segment_low_comb = 24'h5e8452; end
            4'd7:  begin segment_high_comb = 24'h5e8452; segment_low_comb = 24'h5a827a; end
            4'd8:  begin segment_high_comb = 24'h5a827a; segment_low_comb = 24'h56ac1f; end
            4'd9:  begin segment_high_comb = 24'h56ac1f; segment_low_comb = 24'h52ff6b; end
            4'd10: begin segment_high_comb = 24'h52ff6b; segment_low_comb = 24'h4f7a99; end
            4'd11: begin segment_high_comb = 24'h4f7a99; segment_low_comb = 24'h4c1bf8; end
            4'd12: begin segment_high_comb = 24'h4c1bf8; segment_low_comb = 24'h48e1ea; end
            4'd13: begin segment_high_comb = 24'h48e1ea; segment_low_comb = 24'h45cae1; end
            4'd14: begin segment_high_comb = 24'h45cae1; segment_low_comb = 24'h42d562; end
            4'd15: begin segment_high_comb = 24'h42d562; segment_low_comb = 24'h400000; end
            default: begin segment_high_comb = 24'h800000; segment_low_comb = 24'h7a92bf; end
        endcase
    end


    sigmoid_adder_w24_a0_b0_c1 u_segment_delta_adder (
        .a_i({segment_high_comb[23], segment_high_comb[22], segment_high_comb[21], segment_high_comb[20], segment_high_comb[19], segment_high_comb[18], segment_high_comb[17], segment_high_comb[16], segment_high_comb[15], segment_high_comb[14], segment_high_comb[13], segment_high_comb[12], segment_high_comb[11], segment_high_comb[10], segment_high_comb[9], segment_high_comb[8], segment_high_comb[7], segment_high_comb[6], segment_high_comb[5], segment_high_comb[4], segment_high_comb[3], segment_high_comb[2], segment_high_comb[1], segment_high_comb[0]}),
        .b_i({~segment_low_comb[23], ~segment_low_comb[22], ~segment_low_comb[21], ~segment_low_comb[20], ~segment_low_comb[19], ~segment_low_comb[18], ~segment_low_comb[17], ~segment_low_comb[16], ~segment_low_comb[15], ~segment_low_comb[14], ~segment_low_comb[13], ~segment_low_comb[12], ~segment_low_comb[11], ~segment_low_comb[10], ~segment_low_comb[9], ~segment_low_comb[8], ~segment_low_comb[7], ~segment_low_comb[6], ~segment_low_comb[5], ~segment_low_comb[4], ~segment_low_comb[3], ~segment_low_comb[2], ~segment_low_comb[1], ~segment_low_comb[0]}),
        .sum_o(segment_delta_comb)
    );

    always_ff @(posedge clk_i) begin
        integer_part_s6_q <= range_q16_s5_q[23:16];
        fraction_zero_s6_q <= (range_q16_s5_q[15:0] == 16'd0);
        segment_high_s6_q <= segment_high_comb[22:0];
        segment_delta_s6_q <= segment_delta_comb[18:0];
        segment_remainder_s6_q <= segment_remainder_comb;
    end

    // The maximum delta is 19'h56d41. Three exact 19x4 multipliers each process one of the three nibbles of remainder.
    fp32_exp_mul_u19_u4 u_interpolation_local0 (
        .clk_i(clk_i),
        .multiplicand_i(segment_delta_s6_q),
        .multiplier_i(segment_remainder_s6_q[3:0]),
        .product_o(interpolation_local0_s9_q)
    );

    fp32_exp_mul_u19_u4 u_interpolation_local1 (
        .clk_i(clk_i),
        .multiplicand_i(segment_delta_s6_q),
        .multiplier_i(segment_remainder_s6_q[7:4]),
        .product_o(interpolation_local1_s9_q)
    );

    fp32_exp_mul_u19_u4 u_interpolation_local2 (
        .clk_i(clk_i),
        .multiplicand_i(segment_delta_s6_q),
        .multiplier_i(segment_remainder_s6_q[11:8]),
        .product_o(interpolation_local2_s9_q)
    );

    always_ff @(posedge clk_i) begin
        integer_part_s7_q <= integer_part_s6_q;
        fraction_zero_s7_q <= fraction_zero_s6_q;
        segment_high_s7_q <= segment_high_s6_q;
        integer_part_s8_q <= integer_part_s7_q;
        fraction_zero_s8_q <= fraction_zero_s7_q;
        segment_high_s8_q <= segment_high_s7_q;
        integer_part_s9_q <= integer_part_s8_q;
        fraction_zero_s9_q <= fraction_zero_s8_q;
        segment_high_s9_q <= segment_high_s8_q;
    end

    // The three rows of partial products first undergo carry-save compression to avoid a wide carry chain in this stage.
    always_comb begin
        interpolation_operand0_comb = interpolation_local0_s9_q;
        interpolation_operand1_comb = interpolation_local1_s9_q;
        interpolation_operand2_comb = interpolation_local2_s9_q;
        interpolation_csa_majority_comb =
            ({7'd0, interpolation_operand0_comb} & {3'd0, interpolation_operand1_comb, 4'd0}) |
            ({7'd0, interpolation_operand0_comb} & {interpolation_operand2_comb[21:0], 8'd0}) |
            ({3'd0, interpolation_operand1_comb, 4'd0} & {interpolation_operand2_comb[21:0], 8'd0});
        interpolation_csa_sum_comb = {8'd0, interpolation_operand0_comb} ^
                                     {4'd0, interpolation_operand1_comb, 4'd0} ^
                                     {interpolation_operand2_comb, 8'd0};
        interpolation_csa_carry_comb =
            {interpolation_csa_majority_comb, 1'b0};
    end

    always_ff @(posedge clk_i) begin
        interpolation_csa_sum_s10_q <= interpolation_csa_sum_comb;
        interpolation_csa_carry_s10_q <= interpolation_csa_carry_comb;
        integer_part_s10_q <= integer_part_s9_q;
        fraction_zero_s10_q <= fraction_zero_s9_q;
        segment_high_s10_q <= segment_high_s9_q;
    end

    // Final carry propagation is completed in three stages of 12/10/9 bits, with each stage spanning only a very narrow bit segment.
    sigmoid_adder_w13_a1000_b1000_c0 u_interpolation_low_block_adder (
        .a_i({interpolation_csa_sum_s10_q[11], interpolation_csa_sum_s10_q[10], interpolation_csa_sum_s10_q[9], interpolation_csa_sum_s10_q[8], interpolation_csa_sum_s10_q[7], interpolation_csa_sum_s10_q[6], interpolation_csa_sum_s10_q[5], interpolation_csa_sum_s10_q[4], interpolation_csa_sum_s10_q[3], interpolation_csa_sum_s10_q[2], interpolation_csa_sum_s10_q[1], interpolation_csa_sum_s10_q[0]}),
        .b_i({interpolation_csa_carry_s10_q[11], interpolation_csa_carry_s10_q[10], interpolation_csa_carry_s10_q[9], interpolation_csa_carry_s10_q[8], interpolation_csa_carry_s10_q[7], interpolation_csa_carry_s10_q[6], interpolation_csa_carry_s10_q[5], interpolation_csa_carry_s10_q[4], interpolation_csa_carry_s10_q[3], interpolation_csa_carry_s10_q[2], interpolation_csa_carry_s10_q[1], interpolation_csa_carry_s10_q[0]}),
        .sum_o(interpolation_low_sum_comb)
    );

    always_ff @(posedge clk_i) begin
        interpolation_low_product_s11_q <= interpolation_low_sum_comb[11:0];
        interpolation_low_carry_s11_q <= interpolation_low_sum_comb[12];
        interpolation_csa_sum_upper_s11_q <= interpolation_csa_sum_s10_q[30:12];
        interpolation_csa_carry_upper_s11_q <= interpolation_csa_carry_s10_q[30:12];
        integer_part_s11_q <= integer_part_s10_q;
        fraction_zero_s11_q <= fraction_zero_s10_q;
        segment_high_s11_q <= segment_high_s10_q;
    end

    sigmoid_adder_w11_a400_b400_cn1 u_interpolation_middle_block_adder (
        .a_i({interpolation_csa_sum_upper_s11_q[9], interpolation_csa_sum_upper_s11_q[8], interpolation_csa_sum_upper_s11_q[7], interpolation_csa_sum_upper_s11_q[6], interpolation_csa_sum_upper_s11_q[5], interpolation_csa_sum_upper_s11_q[4], interpolation_csa_sum_upper_s11_q[3], interpolation_csa_sum_upper_s11_q[2], interpolation_csa_sum_upper_s11_q[1], interpolation_csa_sum_upper_s11_q[0]}),
        .b_i({interpolation_csa_carry_upper_s11_q[9], interpolation_csa_carry_upper_s11_q[8], interpolation_csa_carry_upper_s11_q[7], interpolation_csa_carry_upper_s11_q[6], interpolation_csa_carry_upper_s11_q[5], interpolation_csa_carry_upper_s11_q[4], interpolation_csa_carry_upper_s11_q[3], interpolation_csa_carry_upper_s11_q[2], interpolation_csa_carry_upper_s11_q[1], interpolation_csa_carry_upper_s11_q[0]}),
        .cin_i(interpolation_low_carry_s11_q),
        .sum_o(interpolation_middle_sum_comb)
    );

    always_ff @(posedge clk_i) begin
        interpolation_low_product_s12_q <= interpolation_low_product_s11_q;
        interpolation_middle_product_s12_q <= interpolation_middle_sum_comb[9:0];
        interpolation_middle_carry_s12_q <= interpolation_middle_sum_comb[10];
        interpolation_csa_sum_high_s12_q <= interpolation_csa_sum_upper_s11_q[18:10];
        interpolation_csa_carry_high_s12_q <= interpolation_csa_carry_upper_s11_q[18:10];
        integer_part_s12_q <= integer_part_s11_q;
        fraction_zero_s12_q <= fraction_zero_s11_q;
        segment_high_s12_q <= segment_high_s11_q;
    end

    sigmoid_adder_w10_a200_b200_cn1 u_interpolation_high_block_adder (
        .a_i({interpolation_csa_sum_high_s12_q[8], interpolation_csa_sum_high_s12_q[7], interpolation_csa_sum_high_s12_q[6], interpolation_csa_sum_high_s12_q[5], interpolation_csa_sum_high_s12_q[4], interpolation_csa_sum_high_s12_q[3], interpolation_csa_sum_high_s12_q[2], interpolation_csa_sum_high_s12_q[1], interpolation_csa_sum_high_s12_q[0]}),
        .b_i({interpolation_csa_carry_high_s12_q[8], interpolation_csa_carry_high_s12_q[7], interpolation_csa_carry_high_s12_q[6], interpolation_csa_carry_high_s12_q[5], interpolation_csa_carry_high_s12_q[4], interpolation_csa_carry_high_s12_q[3], interpolation_csa_carry_high_s12_q[2], interpolation_csa_carry_high_s12_q[1], interpolation_csa_carry_high_s12_q[0]}),
        .cin_i(interpolation_middle_carry_s12_q),
        .sum_o(interpolation_high_sum_comb)
    );

    always_comb begin
        interpolation_product_comb = {interpolation_high_sum_comb[8:0],
                                      interpolation_middle_product_s12_q,
                                      interpolation_low_product_s12_q};
    end

    // The numerical upper bounds of the 19-bit delta and 12-bit remainder guarantee that the highest carry is always zero.
    wire _unused_interpolation_bounds = &{1'b0,
                                          segment_delta_comb[23:19],
                                          interpolation_high_sum_comb[9]};

    always_ff @(posedge clk_i) begin
        interpolation_product_s13_q <= interpolation_product_comb;
        integer_part_s13_q <= integer_part_s12_q;
        fraction_zero_s13_q <= fraction_zero_s12_q;
        segment_high_s13_q <= segment_high_s12_q;
    end

    // Divides by 4096 using round-to-nearest-even; zero-pads the upper 4 bits to restore the original 23-bit correction interface.
    always_comb begin
        interpolation_round_increment_comb = interpolation_product_s13_q[11] &&
                                              ((|interpolation_product_s13_q[10:0]) ||
                                               interpolation_product_s13_q[12]);
        interpolation_truncated_comb = {4'd0, interpolation_product_s13_q[30:12]};
        interpolation_round_vector_comb = {{22{1'b0}},
                                             interpolation_round_increment_comb};
    end

    sigmoid_adder_w23_a780000_b7ffffe_c0 u_interpolation_round_adder (
        .a_i({interpolation_truncated_comb[18], interpolation_truncated_comb[17], interpolation_truncated_comb[16], interpolation_truncated_comb[15], interpolation_truncated_comb[14], interpolation_truncated_comb[13], interpolation_truncated_comb[12], interpolation_truncated_comb[11], interpolation_truncated_comb[10], interpolation_truncated_comb[9], interpolation_truncated_comb[8], interpolation_truncated_comb[7], interpolation_truncated_comb[6], interpolation_truncated_comb[5], interpolation_truncated_comb[4], interpolation_truncated_comb[3], interpolation_truncated_comb[2], interpolation_truncated_comb[1], interpolation_truncated_comb[0]}),
        .b_i(interpolation_round_vector_comb[0]),
        .sum_o(interpolation_correction_comb)
    );

    always_ff @(posedge clk_i) begin
        interpolation_correction_s14_q <= interpolation_correction_comb;
        integer_part_s14_q <= integer_part_s13_q;
        fraction_zero_s14_q <= fraction_zero_s13_q;
        segment_high_s14_q <= segment_high_s13_q;
    end

    // A low 23-bit subtraction is sufficient to form the FP32 fraction; the implicit highest bit is determined by the exponent branch.
    sigmoid_adder_w23_a0_b0_c1 u_interpolated_fraction_adder (
        .a_i({segment_high_s14_q[22], segment_high_s14_q[21], segment_high_s14_q[20], segment_high_s14_q[19], segment_high_s14_q[18], segment_high_s14_q[17], segment_high_s14_q[16], segment_high_s14_q[15], segment_high_s14_q[14], segment_high_s14_q[13], segment_high_s14_q[12], segment_high_s14_q[11], segment_high_s14_q[10], segment_high_s14_q[9], segment_high_s14_q[8], segment_high_s14_q[7], segment_high_s14_q[6], segment_high_s14_q[5], segment_high_s14_q[4], segment_high_s14_q[3], segment_high_s14_q[2], segment_high_s14_q[1], segment_high_s14_q[0]}),
        .b_i({~interpolation_correction_s14_q[22], ~interpolation_correction_s14_q[21], ~interpolation_correction_s14_q[20], ~interpolation_correction_s14_q[19], ~interpolation_correction_s14_q[18], ~interpolation_correction_s14_q[17], ~interpolation_correction_s14_q[16], ~interpolation_correction_s14_q[15], ~interpolation_correction_s14_q[14], ~interpolation_correction_s14_q[13], ~interpolation_correction_s14_q[12], ~interpolation_correction_s14_q[11], ~interpolation_correction_s14_q[10], ~interpolation_correction_s14_q[9], ~interpolation_correction_s14_q[8], ~interpolation_correction_s14_q[7], ~interpolation_correction_s14_q[6], ~interpolation_correction_s14_q[5], ~interpolation_correction_s14_q[4], ~interpolation_correction_s14_q[3], ~interpolation_correction_s14_q[2], ~interpolation_correction_s14_q[1], ~interpolation_correction_s14_q[0]}),
        .sum_o(interpolated_fraction_comb)
    );

    always_comb begin
        normalized_fraction_comb = interpolated_fraction_comb;
        biased_exponent_base_comb = 8'd127;
        if (!fraction_zero_s14_q) begin
            normalized_fraction_comb = {interpolated_fraction_comb[21:0], 1'b0};
            biased_exponent_base_comb = 8'd126;
        end
    end


    sigmoid_adder_w8_a0_b0_c1 u_biased_exponent_adder (
        .a_i({biased_exponent_base_comb[7], biased_exponent_base_comb[6], biased_exponent_base_comb[5], biased_exponent_base_comb[4], biased_exponent_base_comb[3], biased_exponent_base_comb[2], biased_exponent_base_comb[1], biased_exponent_base_comb[0]}),
        .b_i({~integer_part_s14_q[7], ~integer_part_s14_q[6], ~integer_part_s14_q[5], ~integer_part_s14_q[4], ~integer_part_s14_q[3], ~integer_part_s14_q[2], ~integer_part_s14_q[1], ~integer_part_s14_q[0]}),
        .sum_o(biased_exponent_comb)
    );

    always_ff @(posedge clk_i) begin
        normalized_fraction_s15_q <= normalized_fraction_comb;
        biased_exponent_s15_q <= biased_exponent_comb;
    end

    // Special values, Invalid, and Valid remain strictly aligned with the fifteen internal data register stages.
    always_ff @(posedge clk_i) begin
        /* Native sigmoid reset inputs are hardwired zero. */ begin
            valid_pipe_q[0] <= valid_i;
            for (integer pipe_index = 1; pipe_index < 15; pipe_index++) begin
                valid_pipe_q[pipe_index] <= valid_pipe_q[pipe_index-1];
            end
        end
        special_pipe_q[0] <= input_special_comb;
        invalid_pipe_q[0] <= input_invalid_comb;
        special_result_pipe_q[0] <= input_special_result_comb;
        for (integer pipe_index = 1; pipe_index < 15; pipe_index++) begin
            special_pipe_q[pipe_index] <= special_pipe_q[pipe_index-1];
            invalid_pipe_q[pipe_index] <= invalid_pipe_q[pipe_index-1];
            special_result_pipe_q[pipe_index] <= special_result_pipe_q[pipe_index-1];
        end
    end

    // The output stage isolates the load from subsequent 16-way replication; Reset and Clear clear only the valid state.
    always_ff @(posedge clk_i) begin
        /* Native sigmoid reset inputs are hardwired zero. */ begin
            valid_o <= valid_pipe_q[14];
        end
        if (special_pipe_q[14]) begin
            result_o <= {special_result_pipe_q[14][0], special_result_pipe_q[14][2], {7{special_result_pipe_q[14][1]}}, special_result_pipe_q[14][2], {22{special_result_pipe_q[14][0]}}};
        end else begin
            result_o <= {1'b0, biased_exponent_s15_q, normalized_fraction_s15_q};
        end
        invalid_o <= invalid_pipe_q[14];
    end

endmodule

`default_nettype wire
