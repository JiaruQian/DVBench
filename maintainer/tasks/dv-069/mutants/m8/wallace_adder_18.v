/*
 * Copyright (c) 2023-2024 C*Core Technology Co.,Ltd,Suzhou.
 * Ventus-RTL is licensed under Mulan PSL v2.
 * You can use this software according to the terms and conditions of the Mulan PSL v2.
 * You may obtain a copy of Mulan PSL v2 at:
 *          http://license.coscl.org.cn/MulanPSL2
 * THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
 * EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
 * MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
 * See the Mulan PSL v2 for more details. */
// Author: Gu, Zihan
// Description:wallace tree
`timescale 1ns / 1ns

// 18 Input Wallace adder
module Wallace_adder_18 #(parameter WORDLEN=4,
    parameter [WORDLEN-1:0] in_1_ZERO=0,
    parameter [WORDLEN-1:0] in_2_ZERO=0,
    parameter [WORDLEN-1:0] in_3_ZERO=0,
    parameter [WORDLEN-1:0] in_4_ZERO=0,
    parameter [WORDLEN-1:0] in_5_ZERO=0,
    parameter [WORDLEN-1:0] in_6_ZERO=0,
    parameter [WORDLEN-1:0] in_7_ZERO=0,
    parameter [WORDLEN-1:0] in_8_ZERO=0,
    parameter [WORDLEN-1:0] in_9_ZERO=0,
    parameter [WORDLEN-1:0] in_10_ZERO=0,
    parameter [WORDLEN-1:0] in_11_ZERO=0,
    parameter [WORDLEN-1:0] in_12_ZERO=0,
    parameter [WORDLEN-1:0] in_13_ZERO=0,
    parameter [WORDLEN-1:0] in_14_ZERO=0,
    parameter [WORDLEN-1:0] in_15_ZERO=0,
    parameter [WORDLEN-1:0] in_16_ZERO=0,
    parameter [WORDLEN-1:0] in_17_ZERO=0,
    parameter [WORDLEN-1:0] in_18_ZERO=0) (
    input               clk  ,
    input               rst_n,
	input [WORDLEN-$countones(in_1_ZERO)+(|in_1_ZERO)-1:0] in_1,
	input [WORDLEN-$countones(in_2_ZERO)+(|in_2_ZERO)-1:0] in_2,
	input [WORDLEN-$countones(in_3_ZERO)+(|in_3_ZERO)-1:0] in_3,
	input [WORDLEN-$countones(in_4_ZERO)+(|in_4_ZERO)-1:0] in_4,
	input [WORDLEN-$countones(in_5_ZERO)+(|in_5_ZERO)-1:0] in_5,
	input [WORDLEN-$countones(in_6_ZERO)+(|in_6_ZERO)-1:0] in_6,
	input [WORDLEN-$countones(in_7_ZERO)+(|in_7_ZERO)-1:0] in_7,
	input [WORDLEN-$countones(in_8_ZERO)+(|in_8_ZERO)-1:0] in_8,
	input [WORDLEN-$countones(in_9_ZERO)+(|in_9_ZERO)-1:0] in_9,
	input [WORDLEN-$countones(in_10_ZERO)+(|in_10_ZERO)-1:0] in_10,
	input [WORDLEN-$countones(in_11_ZERO)+(|in_11_ZERO)-1:0] in_11,
	input [WORDLEN-$countones(in_12_ZERO)+(|in_12_ZERO)-1:0] in_12,
	input [WORDLEN-$countones(in_13_ZERO)+(|in_13_ZERO)-1:0] in_13,
	input [WORDLEN-$countones(in_14_ZERO)+(|in_14_ZERO)-1:0] in_14,
	input [WORDLEN-$countones(in_15_ZERO)+(|in_15_ZERO)-1:0] in_15,
	input [WORDLEN-$countones(in_16_ZERO)+(|in_16_ZERO)-1:0] in_16,
	input [WORDLEN-$countones(in_17_ZERO)+(|in_17_ZERO)-1:0] in_17,
	input [WORDLEN-$countones(in_18_ZERO)+(|in_18_ZERO)-1:0] in_18,
	output [WORDLEN-1:0] out
);
	wire  [WORDLEN-1:0] s_row_11;
	wire  [WORDLEN-1:0] s_row_12;
	wire  [WORDLEN-1:0] s_row_13;
	wire  [WORDLEN-1:0] s_row_14;
	wire  [WORDLEN-1:0] s_row_15;
	wire  [WORDLEN-1:0] s_row_16;

	wire  [WORDLEN-1:0] s_row_21;
	wire  [WORDLEN-1:0] s_row_22;
	wire  [WORDLEN-1:0] s_row_23;
	wire  [WORDLEN-1:0] s_row_24;

	wire  [WORDLEN-1:0] s_row_31;
	wire  [WORDLEN-1:0] s_row_32;

	wire  [WORDLEN-1:0] s_row_41;
	wire  [WORDLEN-1:0] s_row_42;

	wire  [WORDLEN-1:0] s_row_5;
	wire  [WORDLEN-1:0] s_row_6;


	wire  [WORDLEN-1:0] c_row_11;
	wire  [WORDLEN-1:0] c_row_12;
	wire  [WORDLEN-1:0] c_row_13;
	wire  [WORDLEN-1:0] c_row_14;
	wire  [WORDLEN-1:0] c_row_15;
	wire  [WORDLEN-1:0] c_row_16;

	wire  [WORDLEN-1:0] c_row_21;
	wire  [WORDLEN-1:0] c_row_22;
	wire  [WORDLEN-1:0] c_row_23;
	wire  [WORDLEN-1:0] c_row_24;

	wire  [WORDLEN-1:0] c_row_31;
	wire  [WORDLEN-1:0] c_row_32;

	wire  [WORDLEN-1:0] c_row_41;
	wire  [WORDLEN-1:0] c_row_42;

	wire  [WORDLEN-1:0] c_row_5;
	wire  [WORDLEN-1:0] c_row_6;

    reg   [WORDLEN-1:0] s_row_24_reg;
    reg   [WORDLEN-1:0] c_row_24_reg;
    reg   [WORDLEN-1:0] s_row_31_reg;
	reg   [WORDLEN-1:0] s_row_32_reg;
    reg   [WORDLEN-1:0] c_row_31_reg;
	reg   [WORDLEN-1:0] c_row_32_reg;

    always@(posedge clk or negedge rst_n) begin
      if(!rst_n) begin
        s_row_24_reg <= 'd0;
        c_row_24_reg <= 'd0;
        s_row_31_reg <= 'd0;
        s_row_32_reg <= 'd0;
        c_row_31_reg <= 'd0;
        c_row_32_reg <= 'd0;
      end
      else begin
        s_row_24_reg <= s_row_24;
        c_row_24_reg <= c_row_24;
        s_row_31_reg <= s_row_31;
        s_row_32_reg <= s_row_32;
        c_row_31_reg <= c_row_31;
        c_row_32_reg <= c_row_32;
      end
    end
// Conservative elaboration bounds: marked signals are 0 or X, never 1/Z.
  localparam [WORDLEN-1:0] FA_Row_11_A_NO_ONE = in_1_ZERO;
  localparam [WORDLEN-1:0] FA_Row_11_B_NO_ONE = in_2_ZERO;
  localparam [WORDLEN-1:0] FA_Row_11_C_NO_ONE = in_3_ZERO;
  localparam [WORDLEN-1:0] s_row_11_NO_ONE = FA_Row_11_A_NO_ONE & FA_Row_11_B_NO_ONE & FA_Row_11_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_11_NO_ONE = (FA_Row_11_A_NO_ONE & FA_Row_11_B_NO_ONE) | (FA_Row_11_A_NO_ONE & FA_Row_11_C_NO_ONE) | (FA_Row_11_B_NO_ONE & FA_Row_11_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_12_A_NO_ONE = in_4_ZERO;
  localparam [WORDLEN-1:0] FA_Row_12_B_NO_ONE = in_5_ZERO;
  localparam [WORDLEN-1:0] FA_Row_12_C_NO_ONE = in_6_ZERO;
  localparam [WORDLEN-1:0] s_row_12_NO_ONE = FA_Row_12_A_NO_ONE & FA_Row_12_B_NO_ONE & FA_Row_12_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_12_NO_ONE = (FA_Row_12_A_NO_ONE & FA_Row_12_B_NO_ONE) | (FA_Row_12_A_NO_ONE & FA_Row_12_C_NO_ONE) | (FA_Row_12_B_NO_ONE & FA_Row_12_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_13_A_NO_ONE = in_7_ZERO;
  localparam [WORDLEN-1:0] FA_Row_13_B_NO_ONE = in_8_ZERO;
  localparam [WORDLEN-1:0] FA_Row_13_C_NO_ONE = in_9_ZERO;
  localparam [WORDLEN-1:0] s_row_13_NO_ONE = FA_Row_13_A_NO_ONE & FA_Row_13_B_NO_ONE & FA_Row_13_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_13_NO_ONE = (FA_Row_13_A_NO_ONE & FA_Row_13_B_NO_ONE) | (FA_Row_13_A_NO_ONE & FA_Row_13_C_NO_ONE) | (FA_Row_13_B_NO_ONE & FA_Row_13_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_14_A_NO_ONE = in_10_ZERO;
  localparam [WORDLEN-1:0] FA_Row_14_B_NO_ONE = in_11_ZERO;
  localparam [WORDLEN-1:0] FA_Row_14_C_NO_ONE = in_12_ZERO;
  localparam [WORDLEN-1:0] s_row_14_NO_ONE = FA_Row_14_A_NO_ONE & FA_Row_14_B_NO_ONE & FA_Row_14_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_14_NO_ONE = (FA_Row_14_A_NO_ONE & FA_Row_14_B_NO_ONE) | (FA_Row_14_A_NO_ONE & FA_Row_14_C_NO_ONE) | (FA_Row_14_B_NO_ONE & FA_Row_14_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_15_A_NO_ONE = in_13_ZERO;
  localparam [WORDLEN-1:0] FA_Row_15_B_NO_ONE = in_14_ZERO;
  localparam [WORDLEN-1:0] FA_Row_15_C_NO_ONE = in_15_ZERO;
  localparam [WORDLEN-1:0] s_row_15_NO_ONE = FA_Row_15_A_NO_ONE & FA_Row_15_B_NO_ONE & FA_Row_15_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_15_NO_ONE = (FA_Row_15_A_NO_ONE & FA_Row_15_B_NO_ONE) | (FA_Row_15_A_NO_ONE & FA_Row_15_C_NO_ONE) | (FA_Row_15_B_NO_ONE & FA_Row_15_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_16_A_NO_ONE = in_16_ZERO;
  localparam [WORDLEN-1:0] FA_Row_16_B_NO_ONE = in_17_ZERO;
  localparam [WORDLEN-1:0] FA_Row_16_C_NO_ONE = in_18_ZERO;
  localparam [WORDLEN-1:0] s_row_16_NO_ONE = FA_Row_16_A_NO_ONE & FA_Row_16_B_NO_ONE & FA_Row_16_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_16_NO_ONE = (FA_Row_16_A_NO_ONE & FA_Row_16_B_NO_ONE) | (FA_Row_16_A_NO_ONE & FA_Row_16_C_NO_ONE) | (FA_Row_16_B_NO_ONE & FA_Row_16_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_21_A_NO_ONE = s_row_11_NO_ONE;
  localparam [WORDLEN-1:0] FA_Row_21_B_NO_ONE = {c_row_11_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] FA_Row_21_C_NO_ONE = s_row_12_NO_ONE;
  localparam [WORDLEN-1:0] s_row_21_NO_ONE = FA_Row_21_A_NO_ONE & FA_Row_21_B_NO_ONE & FA_Row_21_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_21_NO_ONE = (FA_Row_21_A_NO_ONE & FA_Row_21_B_NO_ONE) | (FA_Row_21_A_NO_ONE & FA_Row_21_C_NO_ONE) | (FA_Row_21_B_NO_ONE & FA_Row_21_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_22_A_NO_ONE = {c_row_12_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] FA_Row_22_B_NO_ONE = s_row_13_NO_ONE;
  localparam [WORDLEN-1:0] FA_Row_22_C_NO_ONE = {c_row_13_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] s_row_22_NO_ONE = FA_Row_22_A_NO_ONE & FA_Row_22_B_NO_ONE & FA_Row_22_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_22_NO_ONE = (FA_Row_22_A_NO_ONE & FA_Row_22_B_NO_ONE) | (FA_Row_22_A_NO_ONE & FA_Row_22_C_NO_ONE) | (FA_Row_22_B_NO_ONE & FA_Row_22_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_23_A_NO_ONE = s_row_14_NO_ONE;
  localparam [WORDLEN-1:0] FA_Row_23_B_NO_ONE = {c_row_14_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] FA_Row_23_C_NO_ONE = s_row_15_NO_ONE;
  localparam [WORDLEN-1:0] s_row_23_NO_ONE = FA_Row_23_A_NO_ONE & FA_Row_23_B_NO_ONE & FA_Row_23_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_23_NO_ONE = (FA_Row_23_A_NO_ONE & FA_Row_23_B_NO_ONE) | (FA_Row_23_A_NO_ONE & FA_Row_23_C_NO_ONE) | (FA_Row_23_B_NO_ONE & FA_Row_23_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_24_A_NO_ONE = {c_row_15_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] FA_Row_24_B_NO_ONE = s_row_16_NO_ONE;
  localparam [WORDLEN-1:0] FA_Row_24_C_NO_ONE = {c_row_16_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] s_row_24_NO_ONE = FA_Row_24_A_NO_ONE & FA_Row_24_B_NO_ONE & FA_Row_24_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_24_NO_ONE = (FA_Row_24_A_NO_ONE & FA_Row_24_B_NO_ONE) | (FA_Row_24_A_NO_ONE & FA_Row_24_C_NO_ONE) | (FA_Row_24_B_NO_ONE & FA_Row_24_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_31_A_NO_ONE = s_row_21_NO_ONE;
  localparam [WORDLEN-1:0] FA_Row_31_B_NO_ONE = {c_row_21_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] FA_Row_31_C_NO_ONE = s_row_22_NO_ONE;
  localparam [WORDLEN-1:0] s_row_31_NO_ONE = FA_Row_31_A_NO_ONE & FA_Row_31_B_NO_ONE & FA_Row_31_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_31_NO_ONE = (FA_Row_31_A_NO_ONE & FA_Row_31_B_NO_ONE) | (FA_Row_31_A_NO_ONE & FA_Row_31_C_NO_ONE) | (FA_Row_31_B_NO_ONE & FA_Row_31_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_32_A_NO_ONE = {c_row_22_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] FA_Row_32_B_NO_ONE = s_row_23_NO_ONE;
  localparam [WORDLEN-1:0] FA_Row_32_C_NO_ONE = {c_row_23_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] s_row_32_NO_ONE = FA_Row_32_A_NO_ONE & FA_Row_32_B_NO_ONE & FA_Row_32_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_32_NO_ONE = (FA_Row_32_A_NO_ONE & FA_Row_32_B_NO_ONE) | (FA_Row_32_A_NO_ONE & FA_Row_32_C_NO_ONE) | (FA_Row_32_B_NO_ONE & FA_Row_32_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_41_A_NO_ONE = s_row_31_NO_ONE;
  localparam [WORDLEN-1:0] FA_Row_41_B_NO_ONE = {c_row_31_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] FA_Row_41_C_NO_ONE = s_row_32_NO_ONE;
  localparam [WORDLEN-1:0] s_row_41_NO_ONE = FA_Row_41_A_NO_ONE & FA_Row_41_B_NO_ONE & FA_Row_41_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_41_NO_ONE = (FA_Row_41_A_NO_ONE & FA_Row_41_B_NO_ONE) | (FA_Row_41_A_NO_ONE & FA_Row_41_C_NO_ONE) | (FA_Row_41_B_NO_ONE & FA_Row_41_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_42_A_NO_ONE = {c_row_32_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] FA_Row_42_B_NO_ONE = s_row_24_NO_ONE;
  localparam [WORDLEN-1:0] FA_Row_42_C_NO_ONE = {c_row_24_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] s_row_42_NO_ONE = FA_Row_42_A_NO_ONE & FA_Row_42_B_NO_ONE & FA_Row_42_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_42_NO_ONE = (FA_Row_42_A_NO_ONE & FA_Row_42_B_NO_ONE) | (FA_Row_42_A_NO_ONE & FA_Row_42_C_NO_ONE) | (FA_Row_42_B_NO_ONE & FA_Row_42_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_5_A_NO_ONE = s_row_41_NO_ONE;
  localparam [WORDLEN-1:0] FA_Row_5_B_NO_ONE = {c_row_41_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] FA_Row_5_C_NO_ONE = s_row_42_NO_ONE;
  localparam [WORDLEN-1:0] s_row_5_NO_ONE = FA_Row_5_A_NO_ONE & FA_Row_5_B_NO_ONE & FA_Row_5_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_5_NO_ONE = (FA_Row_5_A_NO_ONE & FA_Row_5_B_NO_ONE) | (FA_Row_5_A_NO_ONE & FA_Row_5_C_NO_ONE) | (FA_Row_5_B_NO_ONE & FA_Row_5_C_NO_ONE);
  localparam [WORDLEN-1:0] FA_Row_6_A_NO_ONE = s_row_5_NO_ONE;
  localparam [WORDLEN-1:0] FA_Row_6_B_NO_ONE = {c_row_5_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] FA_Row_6_C_NO_ONE = {c_row_42_NO_ONE[WORDLEN-2:0], 1'b1};
  localparam [WORDLEN-1:0] s_row_6_NO_ONE = FA_Row_6_A_NO_ONE & FA_Row_6_B_NO_ONE & FA_Row_6_C_NO_ONE;
  localparam [WORDLEN-1:0] c_row_6_NO_ONE = (FA_Row_6_A_NO_ONE & FA_Row_6_B_NO_ONE) | (FA_Row_6_A_NO_ONE & FA_Row_6_C_NO_ONE) | (FA_Row_6_B_NO_ONE & FA_Row_6_C_NO_ONE);
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_11
  localparam integer IN_1_INDEX = in_1_ZERO[bit_index] ? 0 : bit_index - $countones(in_1_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_1_ZERO);
  localparam integer IN_2_INDEX = in_2_ZERO[bit_index] ? 0 : bit_index - $countones(in_2_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_2_ZERO);
  localparam integer IN_3_INDEX = in_3_ZERO[bit_index] ? 0 : bit_index - $countones(in_3_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_3_ZERO);
  if (FA_Row_11_A_NO_ONE[bit_index] || FA_Row_11_B_NO_ONE[bit_index] || FA_Row_11_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_11_A_NO_ONE[bit_index] && FA_Row_11_B_NO_ONE[bit_index] && FA_Row_11_C_NO_ONE[bit_index]) begin : no_one_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    if ((in_1_ZERO[bit_index]) == 0 && (in_2_ZERO[bit_index]) == 0 && (in_3_ZERO[bit_index]) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = in_1[IN_1_INDEX] | in_2[IN_2_INDEX];
    	    carry_2 = in_1[IN_1_INDEX] & in_2[IN_2_INDEX];
    	    carry_1 = in_3[IN_3_INDEX] & s_prime;
    	  end
    	  assign c_row_11[bit_index] = carry_1 | carry_2;
    	  assign s_row_11[bit_index] = in_3[IN_3_INDEX] | s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 1 && (in_2_ZERO[bit_index]) == 0 && (in_3_ZERO[bit_index]) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = ~(~in_2[IN_2_INDEX]);
    	    carry_1 = in_3[IN_3_INDEX] & s_prime;
    	  end
    	  assign c_row_11[bit_index] = carry_1;
    	  assign s_row_11[bit_index] = in_3[IN_3_INDEX] | s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 0 && (in_2_ZERO[bit_index]) == 1 && (in_3_ZERO[bit_index]) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = ~(~in_1[IN_1_INDEX]);
    	    carry_1 = in_3[IN_3_INDEX] & s_prime;
    	  end
    	  assign c_row_11[bit_index] = carry_1;
    	  assign s_row_11[bit_index] = in_3[IN_3_INDEX] | s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 1 && (in_2_ZERO[bit_index]) == 1 && (in_3_ZERO[bit_index]) == 0) begin : literal_3
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_11[bit_index] = s_prime;
    	  assign s_row_11[bit_index] = in_3[IN_3_INDEX] | s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 0 && (in_2_ZERO[bit_index]) == 0 && (in_3_ZERO[bit_index]) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = in_1[IN_1_INDEX] | in_2[IN_2_INDEX];
    	    carry_2 = in_1[IN_1_INDEX] & in_2[IN_2_INDEX];
    	  end
    	  assign c_row_11[bit_index] = carry_2;
    	  assign s_row_11[bit_index] = s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 1 && (in_2_ZERO[bit_index]) == 0 && (in_3_ZERO[bit_index]) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = ~(~in_2[IN_2_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_11[bit_index] = carry_zero;
    	  assign s_row_11[bit_index] = s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 0 && (in_2_ZERO[bit_index]) == 1 && (in_3_ZERO[bit_index]) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = ~(~in_1[IN_1_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_11[bit_index] = carry_zero;
    	  assign s_row_11[bit_index] = s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 1 && (in_2_ZERO[bit_index]) == 1 && (in_3_ZERO[bit_index]) == 1) begin : literal_7
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_11[bit_index] = s_prime;
    	  assign s_row_11[bit_index] = s_prime;
    end
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    if ((in_1_ZERO[bit_index]) == 0 && (in_2_ZERO[bit_index]) == 0 && (in_3_ZERO[bit_index]) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = in_1[IN_1_INDEX] ^ in_2[IN_2_INDEX];
    	    carry_2 = in_1[IN_1_INDEX] & in_2[IN_2_INDEX];
    	    carry_1 = in_3[IN_3_INDEX] & s_prime;
    	  end
    	  assign c_row_11[bit_index] = carry_1 | carry_2;
    	  assign s_row_11[bit_index] = in_3[IN_3_INDEX] ^ s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 1 && (in_2_ZERO[bit_index]) == 0 && (in_3_ZERO[bit_index]) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = ~(~in_2[IN_2_INDEX]);
    	    carry_1 = in_3[IN_3_INDEX] & s_prime;
    	  end
    	  assign c_row_11[bit_index] = carry_1;
    	  assign s_row_11[bit_index] = in_3[IN_3_INDEX] ^ s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 0 && (in_2_ZERO[bit_index]) == 1 && (in_3_ZERO[bit_index]) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = ~(~in_1[IN_1_INDEX]);
    	    carry_1 = in_3[IN_3_INDEX] & s_prime;
    	  end
    	  assign c_row_11[bit_index] = carry_1;
    	  assign s_row_11[bit_index] = in_3[IN_3_INDEX] ^ s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 1 && (in_2_ZERO[bit_index]) == 1 && (in_3_ZERO[bit_index]) == 0) begin : literal_3
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_11[bit_index] = s_prime;
    	  assign s_row_11[bit_index] = in_3[IN_3_INDEX] ^ s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 0 && (in_2_ZERO[bit_index]) == 0 && (in_3_ZERO[bit_index]) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = in_1[IN_1_INDEX] ^ in_2[IN_2_INDEX];
    	    carry_2 = in_1[IN_1_INDEX] & in_2[IN_2_INDEX];
    	  end
    	  assign c_row_11[bit_index] = carry_2;
    	  assign s_row_11[bit_index] = s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 1 && (in_2_ZERO[bit_index]) == 0 && (in_3_ZERO[bit_index]) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = ~(~in_2[IN_2_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_11[bit_index] = carry_zero;
    	  assign s_row_11[bit_index] = s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 0 && (in_2_ZERO[bit_index]) == 1 && (in_3_ZERO[bit_index]) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = ~(~in_1[IN_1_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_11[bit_index] = carry_zero;
    	  assign s_row_11[bit_index] = s_prime;
    end
    else if ((in_1_ZERO[bit_index]) == 1 && (in_2_ZERO[bit_index]) == 1 && (in_3_ZERO[bit_index]) == 1) begin : literal_7
    	  always @(in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_11[bit_index] = s_prime;
    	  assign s_row_11[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO(in_1_ZERO[bit_index]), .B_ZERO(in_2_ZERO[bit_index]), .C_ZERO(in_3_ZERO[bit_index])) cell_adder
      (in_1[IN_1_INDEX], in_2[IN_2_INDEX], in_3[IN_3_INDEX], s_row_11[bit_index], c_row_11[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_12
  localparam integer IN_4_INDEX = in_4_ZERO[bit_index] ? 0 : bit_index - $countones(in_4_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_4_ZERO);
  localparam integer IN_5_INDEX = in_5_ZERO[bit_index] ? 0 : bit_index - $countones(in_5_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_5_ZERO);
  localparam integer IN_6_INDEX = in_6_ZERO[bit_index] ? 0 : bit_index - $countones(in_6_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_6_ZERO);
  if (FA_Row_12_A_NO_ONE[bit_index] || FA_Row_12_B_NO_ONE[bit_index] || FA_Row_12_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_12_A_NO_ONE[bit_index] && FA_Row_12_B_NO_ONE[bit_index] && FA_Row_12_C_NO_ONE[bit_index]) begin : no_one_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    if ((in_4_ZERO[bit_index]) == 0 && (in_5_ZERO[bit_index]) == 0 && (in_6_ZERO[bit_index]) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = in_4[IN_4_INDEX] | in_5[IN_5_INDEX];
    	    carry_2 = in_4[IN_4_INDEX] & in_5[IN_5_INDEX];
    	    carry_1 = in_6[IN_6_INDEX] & s_prime;
    	  end
    	  assign c_row_12[bit_index] = carry_1 | carry_2;
    	  assign s_row_12[bit_index] = in_6[IN_6_INDEX] | s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 1 && (in_5_ZERO[bit_index]) == 0 && (in_6_ZERO[bit_index]) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = ~(~in_5[IN_5_INDEX]);
    	    carry_1 = in_6[IN_6_INDEX] & s_prime;
    	  end
    	  assign c_row_12[bit_index] = carry_1;
    	  assign s_row_12[bit_index] = in_6[IN_6_INDEX] | s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 0 && (in_5_ZERO[bit_index]) == 1 && (in_6_ZERO[bit_index]) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = ~(~in_4[IN_4_INDEX]);
    	    carry_1 = in_6[IN_6_INDEX] & s_prime;
    	  end
    	  assign c_row_12[bit_index] = carry_1;
    	  assign s_row_12[bit_index] = in_6[IN_6_INDEX] | s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 1 && (in_5_ZERO[bit_index]) == 1 && (in_6_ZERO[bit_index]) == 0) begin : literal_3
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_12[bit_index] = s_prime;
    	  assign s_row_12[bit_index] = in_6[IN_6_INDEX] | s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 0 && (in_5_ZERO[bit_index]) == 0 && (in_6_ZERO[bit_index]) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = in_4[IN_4_INDEX] | in_5[IN_5_INDEX];
    	    carry_2 = in_4[IN_4_INDEX] & in_5[IN_5_INDEX];
    	  end
    	  assign c_row_12[bit_index] = carry_2;
    	  assign s_row_12[bit_index] = s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 1 && (in_5_ZERO[bit_index]) == 0 && (in_6_ZERO[bit_index]) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = ~(~in_5[IN_5_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_12[bit_index] = carry_zero;
    	  assign s_row_12[bit_index] = s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 0 && (in_5_ZERO[bit_index]) == 1 && (in_6_ZERO[bit_index]) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = ~(~in_4[IN_4_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_12[bit_index] = carry_zero;
    	  assign s_row_12[bit_index] = s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 1 && (in_5_ZERO[bit_index]) == 1 && (in_6_ZERO[bit_index]) == 1) begin : literal_7
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_12[bit_index] = s_prime;
    	  assign s_row_12[bit_index] = s_prime;
    end
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    if ((in_4_ZERO[bit_index]) == 0 && (in_5_ZERO[bit_index]) == 0 && (in_6_ZERO[bit_index]) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = in_4[IN_4_INDEX] ^ in_5[IN_5_INDEX];
    	    carry_2 = in_4[IN_4_INDEX] & in_5[IN_5_INDEX];
    	    carry_1 = in_6[IN_6_INDEX] & s_prime;
    	  end
    	  assign c_row_12[bit_index] = carry_1 | carry_2;
    	  assign s_row_12[bit_index] = in_6[IN_6_INDEX] ^ s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 1 && (in_5_ZERO[bit_index]) == 0 && (in_6_ZERO[bit_index]) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = ~(~in_5[IN_5_INDEX]);
    	    carry_1 = in_6[IN_6_INDEX] & s_prime;
    	  end
    	  assign c_row_12[bit_index] = carry_1;
    	  assign s_row_12[bit_index] = in_6[IN_6_INDEX] ^ s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 0 && (in_5_ZERO[bit_index]) == 1 && (in_6_ZERO[bit_index]) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = ~(~in_4[IN_4_INDEX]);
    	    carry_1 = in_6[IN_6_INDEX] & s_prime;
    	  end
    	  assign c_row_12[bit_index] = carry_1;
    	  assign s_row_12[bit_index] = in_6[IN_6_INDEX] ^ s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 1 && (in_5_ZERO[bit_index]) == 1 && (in_6_ZERO[bit_index]) == 0) begin : literal_3
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_12[bit_index] = s_prime;
    	  assign s_row_12[bit_index] = in_6[IN_6_INDEX] ^ s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 0 && (in_5_ZERO[bit_index]) == 0 && (in_6_ZERO[bit_index]) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = in_4[IN_4_INDEX] ^ in_5[IN_5_INDEX];
    	    carry_2 = in_4[IN_4_INDEX] & in_5[IN_5_INDEX];
    	  end
    	  assign c_row_12[bit_index] = carry_2;
    	  assign s_row_12[bit_index] = s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 1 && (in_5_ZERO[bit_index]) == 0 && (in_6_ZERO[bit_index]) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = ~(~in_5[IN_5_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_12[bit_index] = carry_zero;
    	  assign s_row_12[bit_index] = s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 0 && (in_5_ZERO[bit_index]) == 1 && (in_6_ZERO[bit_index]) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = ~(~in_4[IN_4_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_12[bit_index] = carry_zero;
    	  assign s_row_12[bit_index] = s_prime;
    end
    else if ((in_4_ZERO[bit_index]) == 1 && (in_5_ZERO[bit_index]) == 1 && (in_6_ZERO[bit_index]) == 1) begin : literal_7
    	  always @(in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_12[bit_index] = s_prime;
    	  assign s_row_12[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO(in_4_ZERO[bit_index]), .B_ZERO(in_5_ZERO[bit_index]), .C_ZERO(in_6_ZERO[bit_index])) cell_adder
      (in_4[IN_4_INDEX], in_5[IN_5_INDEX], in_6[IN_6_INDEX], s_row_12[bit_index], c_row_12[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_13
  localparam integer IN_7_INDEX = in_7_ZERO[bit_index] ? 0 : bit_index - $countones(in_7_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_7_ZERO);
  localparam integer IN_8_INDEX = in_8_ZERO[bit_index] ? 0 : bit_index - $countones(in_8_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_8_ZERO);
  localparam integer IN_9_INDEX = in_9_ZERO[bit_index] ? 0 : bit_index - $countones(in_9_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_9_ZERO);
  if (FA_Row_13_A_NO_ONE[bit_index] || FA_Row_13_B_NO_ONE[bit_index] || FA_Row_13_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_13_A_NO_ONE[bit_index] && FA_Row_13_B_NO_ONE[bit_index] && FA_Row_13_C_NO_ONE[bit_index]) begin : no_one_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    if ((in_7_ZERO[bit_index]) == 0 && (in_8_ZERO[bit_index]) == 0 && (in_9_ZERO[bit_index]) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = in_7[IN_7_INDEX] | in_8[IN_8_INDEX];
    	    carry_2 = in_7[IN_7_INDEX] & in_8[IN_8_INDEX];
    	    carry_1 = in_9[IN_9_INDEX] & s_prime;
    	  end
    	  assign c_row_13[bit_index] = carry_1 | carry_2;
    	  assign s_row_13[bit_index] = in_9[IN_9_INDEX] | s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 1 && (in_8_ZERO[bit_index]) == 0 && (in_9_ZERO[bit_index]) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = ~(~in_8[IN_8_INDEX]);
    	    carry_1 = in_9[IN_9_INDEX] & s_prime;
    	  end
    	  assign c_row_13[bit_index] = carry_1;
    	  assign s_row_13[bit_index] = in_9[IN_9_INDEX] | s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 0 && (in_8_ZERO[bit_index]) == 1 && (in_9_ZERO[bit_index]) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = ~(~in_7[IN_7_INDEX]);
    	    carry_1 = in_9[IN_9_INDEX] & s_prime;
    	  end
    	  assign c_row_13[bit_index] = carry_1;
    	  assign s_row_13[bit_index] = in_9[IN_9_INDEX] | s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 1 && (in_8_ZERO[bit_index]) == 1 && (in_9_ZERO[bit_index]) == 0) begin : literal_3
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_13[bit_index] = s_prime;
    	  assign s_row_13[bit_index] = in_9[IN_9_INDEX] | s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 0 && (in_8_ZERO[bit_index]) == 0 && (in_9_ZERO[bit_index]) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = in_7[IN_7_INDEX] | in_8[IN_8_INDEX];
    	    carry_2 = in_7[IN_7_INDEX] & in_8[IN_8_INDEX];
    	  end
    	  assign c_row_13[bit_index] = carry_2;
    	  assign s_row_13[bit_index] = s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 1 && (in_8_ZERO[bit_index]) == 0 && (in_9_ZERO[bit_index]) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = ~(~in_8[IN_8_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_13[bit_index] = carry_zero;
    	  assign s_row_13[bit_index] = s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 0 && (in_8_ZERO[bit_index]) == 1 && (in_9_ZERO[bit_index]) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = ~(~in_7[IN_7_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_13[bit_index] = carry_zero;
    	  assign s_row_13[bit_index] = s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 1 && (in_8_ZERO[bit_index]) == 1 && (in_9_ZERO[bit_index]) == 1) begin : literal_7
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_13[bit_index] = s_prime;
    	  assign s_row_13[bit_index] = s_prime;
    end
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    if ((in_7_ZERO[bit_index]) == 0 && (in_8_ZERO[bit_index]) == 0 && (in_9_ZERO[bit_index]) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = in_7[IN_7_INDEX] ^ in_8[IN_8_INDEX];
    	    carry_2 = in_7[IN_7_INDEX] & in_8[IN_8_INDEX];
    	    carry_1 = in_9[IN_9_INDEX] & s_prime;
    	  end
    	  assign c_row_13[bit_index] = carry_1 | carry_2;
    	  assign s_row_13[bit_index] = in_9[IN_9_INDEX] ^ s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 1 && (in_8_ZERO[bit_index]) == 0 && (in_9_ZERO[bit_index]) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = ~(~in_8[IN_8_INDEX]);
    	    carry_1 = in_9[IN_9_INDEX] & s_prime;
    	  end
    	  assign c_row_13[bit_index] = carry_1;
    	  assign s_row_13[bit_index] = in_9[IN_9_INDEX] ^ s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 0 && (in_8_ZERO[bit_index]) == 1 && (in_9_ZERO[bit_index]) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = ~(~in_7[IN_7_INDEX]);
    	    carry_1 = in_9[IN_9_INDEX] & s_prime;
    	  end
    	  assign c_row_13[bit_index] = carry_1;
    	  assign s_row_13[bit_index] = in_9[IN_9_INDEX] ^ s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 1 && (in_8_ZERO[bit_index]) == 1 && (in_9_ZERO[bit_index]) == 0) begin : literal_3
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_13[bit_index] = s_prime;
    	  assign s_row_13[bit_index] = in_9[IN_9_INDEX] ^ s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 0 && (in_8_ZERO[bit_index]) == 0 && (in_9_ZERO[bit_index]) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = in_7[IN_7_INDEX] ^ in_8[IN_8_INDEX];
    	    carry_2 = in_7[IN_7_INDEX] & in_8[IN_8_INDEX];
    	  end
    	  assign c_row_13[bit_index] = carry_2;
    	  assign s_row_13[bit_index] = s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 1 && (in_8_ZERO[bit_index]) == 0 && (in_9_ZERO[bit_index]) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = ~(~in_8[IN_8_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_13[bit_index] = carry_zero;
    	  assign s_row_13[bit_index] = s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 0 && (in_8_ZERO[bit_index]) == 1 && (in_9_ZERO[bit_index]) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = ~(~in_7[IN_7_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_13[bit_index] = carry_zero;
    	  assign s_row_13[bit_index] = s_prime;
    end
    else if ((in_7_ZERO[bit_index]) == 1 && (in_8_ZERO[bit_index]) == 1 && (in_9_ZERO[bit_index]) == 1) begin : literal_7
    	  always @(in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_13[bit_index] = s_prime;
    	  assign s_row_13[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO(in_7_ZERO[bit_index]), .B_ZERO(in_8_ZERO[bit_index]), .C_ZERO(in_9_ZERO[bit_index])) cell_adder
      (in_7[IN_7_INDEX], in_8[IN_8_INDEX], in_9[IN_9_INDEX], s_row_13[bit_index], c_row_13[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_14
  localparam integer IN_10_INDEX = in_10_ZERO[bit_index] ? 0 : bit_index - $countones(in_10_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_10_ZERO);
  localparam integer IN_11_INDEX = in_11_ZERO[bit_index] ? 0 : bit_index - $countones(in_11_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_11_ZERO);
  localparam integer IN_12_INDEX = in_12_ZERO[bit_index] ? 0 : bit_index - $countones(in_12_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_12_ZERO);
  if (FA_Row_14_A_NO_ONE[bit_index] || FA_Row_14_B_NO_ONE[bit_index] || FA_Row_14_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_14_A_NO_ONE[bit_index] && FA_Row_14_B_NO_ONE[bit_index] && FA_Row_14_C_NO_ONE[bit_index]) begin : no_one_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    if ((in_10_ZERO[bit_index]) == 0 && (in_11_ZERO[bit_index]) == 0 && (in_12_ZERO[bit_index]) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = in_10[IN_10_INDEX] | in_11[IN_11_INDEX];
    	    carry_2 = in_10[IN_10_INDEX] & in_11[IN_11_INDEX];
    	    carry_1 = in_12[IN_12_INDEX] & s_prime;
    	  end
    	  assign c_row_14[bit_index] = carry_1 | carry_2;
    	  assign s_row_14[bit_index] = in_12[IN_12_INDEX] | s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 1 && (in_11_ZERO[bit_index]) == 0 && (in_12_ZERO[bit_index]) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = ~(~in_11[IN_11_INDEX]);
    	    carry_1 = in_12[IN_12_INDEX] & s_prime;
    	  end
    	  assign c_row_14[bit_index] = carry_1;
    	  assign s_row_14[bit_index] = in_12[IN_12_INDEX] | s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 0 && (in_11_ZERO[bit_index]) == 1 && (in_12_ZERO[bit_index]) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = ~(~in_10[IN_10_INDEX]);
    	    carry_1 = in_12[IN_12_INDEX] & s_prime;
    	  end
    	  assign c_row_14[bit_index] = carry_1;
    	  assign s_row_14[bit_index] = in_12[IN_12_INDEX] | s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 1 && (in_11_ZERO[bit_index]) == 1 && (in_12_ZERO[bit_index]) == 0) begin : literal_3
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_14[bit_index] = s_prime;
    	  assign s_row_14[bit_index] = in_12[IN_12_INDEX] | s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 0 && (in_11_ZERO[bit_index]) == 0 && (in_12_ZERO[bit_index]) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = in_10[IN_10_INDEX] | in_11[IN_11_INDEX];
    	    carry_2 = in_10[IN_10_INDEX] & in_11[IN_11_INDEX];
    	  end
    	  assign c_row_14[bit_index] = carry_2;
    	  assign s_row_14[bit_index] = s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 1 && (in_11_ZERO[bit_index]) == 0 && (in_12_ZERO[bit_index]) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = ~(~in_11[IN_11_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_14[bit_index] = carry_zero;
    	  assign s_row_14[bit_index] = s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 0 && (in_11_ZERO[bit_index]) == 1 && (in_12_ZERO[bit_index]) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = ~(~in_10[IN_10_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_14[bit_index] = carry_zero;
    	  assign s_row_14[bit_index] = s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 1 && (in_11_ZERO[bit_index]) == 1 && (in_12_ZERO[bit_index]) == 1) begin : literal_7
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_14[bit_index] = s_prime;
    	  assign s_row_14[bit_index] = s_prime;
    end
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    if ((in_10_ZERO[bit_index]) == 0 && (in_11_ZERO[bit_index]) == 0 && (in_12_ZERO[bit_index]) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = in_10[IN_10_INDEX] ^ in_11[IN_11_INDEX];
    	    carry_2 = in_10[IN_10_INDEX] & in_11[IN_11_INDEX];
    	    carry_1 = in_12[IN_12_INDEX] & s_prime;
    	  end
    	  assign c_row_14[bit_index] = carry_1 | carry_2;
    	  assign s_row_14[bit_index] = in_12[IN_12_INDEX] ^ s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 1 && (in_11_ZERO[bit_index]) == 0 && (in_12_ZERO[bit_index]) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = ~(~in_11[IN_11_INDEX]);
    	    carry_1 = in_12[IN_12_INDEX] & s_prime;
    	  end
    	  assign c_row_14[bit_index] = carry_1;
    	  assign s_row_14[bit_index] = in_12[IN_12_INDEX] ^ s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 0 && (in_11_ZERO[bit_index]) == 1 && (in_12_ZERO[bit_index]) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = ~(~in_10[IN_10_INDEX]);
    	    carry_1 = in_12[IN_12_INDEX] & s_prime;
    	  end
    	  assign c_row_14[bit_index] = carry_1;
    	  assign s_row_14[bit_index] = in_12[IN_12_INDEX] ^ s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 1 && (in_11_ZERO[bit_index]) == 1 && (in_12_ZERO[bit_index]) == 0) begin : literal_3
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_14[bit_index] = s_prime;
    	  assign s_row_14[bit_index] = in_12[IN_12_INDEX] ^ s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 0 && (in_11_ZERO[bit_index]) == 0 && (in_12_ZERO[bit_index]) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = in_10[IN_10_INDEX] ^ in_11[IN_11_INDEX];
    	    carry_2 = in_10[IN_10_INDEX] & in_11[IN_11_INDEX];
    	  end
    	  assign c_row_14[bit_index] = carry_2;
    	  assign s_row_14[bit_index] = s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 1 && (in_11_ZERO[bit_index]) == 0 && (in_12_ZERO[bit_index]) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = ~(~in_11[IN_11_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_14[bit_index] = carry_zero;
    	  assign s_row_14[bit_index] = s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 0 && (in_11_ZERO[bit_index]) == 1 && (in_12_ZERO[bit_index]) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = ~(~in_10[IN_10_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_14[bit_index] = carry_zero;
    	  assign s_row_14[bit_index] = s_prime;
    end
    else if ((in_10_ZERO[bit_index]) == 1 && (in_11_ZERO[bit_index]) == 1 && (in_12_ZERO[bit_index]) == 1) begin : literal_7
    	  always @(in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_14[bit_index] = s_prime;
    	  assign s_row_14[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO(in_10_ZERO[bit_index]), .B_ZERO(in_11_ZERO[bit_index]), .C_ZERO(in_12_ZERO[bit_index])) cell_adder
      (in_10[IN_10_INDEX], in_11[IN_11_INDEX], in_12[IN_12_INDEX], s_row_14[bit_index], c_row_14[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_15
  localparam integer IN_13_INDEX = in_13_ZERO[bit_index] ? 0 : bit_index - $countones(in_13_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_13_ZERO);
  localparam integer IN_14_INDEX = in_14_ZERO[bit_index] ? 0 : bit_index - $countones(in_14_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_14_ZERO);
  localparam integer IN_15_INDEX = in_15_ZERO[bit_index] ? 0 : bit_index - $countones(in_15_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_15_ZERO);
  if (FA_Row_15_A_NO_ONE[bit_index] || FA_Row_15_B_NO_ONE[bit_index] || FA_Row_15_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_15_A_NO_ONE[bit_index] && FA_Row_15_B_NO_ONE[bit_index] && FA_Row_15_C_NO_ONE[bit_index]) begin : no_one_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    if ((in_13_ZERO[bit_index]) == 0 && (in_14_ZERO[bit_index]) == 0 && (in_15_ZERO[bit_index]) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = in_13[IN_13_INDEX] | in_14[IN_14_INDEX];
    	    carry_2 = in_13[IN_13_INDEX] & in_14[IN_14_INDEX];
    	    carry_1 = in_15[IN_15_INDEX] & s_prime;
    	  end
    	  assign c_row_15[bit_index] = carry_1 | carry_2;
    	  assign s_row_15[bit_index] = in_15[IN_15_INDEX] | s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 1 && (in_14_ZERO[bit_index]) == 0 && (in_15_ZERO[bit_index]) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = ~(~in_14[IN_14_INDEX]);
    	    carry_1 = in_15[IN_15_INDEX] & s_prime;
    	  end
    	  assign c_row_15[bit_index] = carry_1;
    	  assign s_row_15[bit_index] = in_15[IN_15_INDEX] | s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 0 && (in_14_ZERO[bit_index]) == 1 && (in_15_ZERO[bit_index]) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = ~(~in_13[IN_13_INDEX]);
    	    carry_1 = in_15[IN_15_INDEX] & s_prime;
    	  end
    	  assign c_row_15[bit_index] = carry_1;
    	  assign s_row_15[bit_index] = in_15[IN_15_INDEX] | s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 1 && (in_14_ZERO[bit_index]) == 1 && (in_15_ZERO[bit_index]) == 0) begin : literal_3
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_15[bit_index] = s_prime;
    	  assign s_row_15[bit_index] = in_15[IN_15_INDEX] | s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 0 && (in_14_ZERO[bit_index]) == 0 && (in_15_ZERO[bit_index]) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = in_13[IN_13_INDEX] | in_14[IN_14_INDEX];
    	    carry_2 = in_13[IN_13_INDEX] & in_14[IN_14_INDEX];
    	  end
    	  assign c_row_15[bit_index] = carry_2;
    	  assign s_row_15[bit_index] = s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 1 && (in_14_ZERO[bit_index]) == 0 && (in_15_ZERO[bit_index]) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = ~(~in_14[IN_14_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_15[bit_index] = carry_zero;
    	  assign s_row_15[bit_index] = s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 0 && (in_14_ZERO[bit_index]) == 1 && (in_15_ZERO[bit_index]) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = ~(~in_13[IN_13_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_15[bit_index] = carry_zero;
    	  assign s_row_15[bit_index] = s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 1 && (in_14_ZERO[bit_index]) == 1 && (in_15_ZERO[bit_index]) == 1) begin : literal_7
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_15[bit_index] = s_prime;
    	  assign s_row_15[bit_index] = s_prime;
    end
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    if ((in_13_ZERO[bit_index]) == 0 && (in_14_ZERO[bit_index]) == 0 && (in_15_ZERO[bit_index]) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = in_13[IN_13_INDEX] ^ in_14[IN_14_INDEX];
    	    carry_2 = in_13[IN_13_INDEX] & in_14[IN_14_INDEX];
    	    carry_1 = in_15[IN_15_INDEX] & s_prime;
    	  end
    	  assign c_row_15[bit_index] = carry_1 | carry_2;
    	  assign s_row_15[bit_index] = in_15[IN_15_INDEX] ^ s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 1 && (in_14_ZERO[bit_index]) == 0 && (in_15_ZERO[bit_index]) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = ~(~in_14[IN_14_INDEX]);
    	    carry_1 = in_15[IN_15_INDEX] & s_prime;
    	  end
    	  assign c_row_15[bit_index] = carry_1;
    	  assign s_row_15[bit_index] = in_15[IN_15_INDEX] ^ s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 0 && (in_14_ZERO[bit_index]) == 1 && (in_15_ZERO[bit_index]) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = ~(~in_13[IN_13_INDEX]);
    	    carry_1 = in_15[IN_15_INDEX] & s_prime;
    	  end
    	  assign c_row_15[bit_index] = carry_1;
    	  assign s_row_15[bit_index] = in_15[IN_15_INDEX] ^ s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 1 && (in_14_ZERO[bit_index]) == 1 && (in_15_ZERO[bit_index]) == 0) begin : literal_3
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_15[bit_index] = s_prime;
    	  assign s_row_15[bit_index] = in_15[IN_15_INDEX] ^ s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 0 && (in_14_ZERO[bit_index]) == 0 && (in_15_ZERO[bit_index]) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = in_13[IN_13_INDEX] ^ in_14[IN_14_INDEX];
    	    carry_2 = in_13[IN_13_INDEX] & in_14[IN_14_INDEX];
    	  end
    	  assign c_row_15[bit_index] = carry_2;
    	  assign s_row_15[bit_index] = s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 1 && (in_14_ZERO[bit_index]) == 0 && (in_15_ZERO[bit_index]) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = ~(~in_14[IN_14_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_15[bit_index] = carry_zero;
    	  assign s_row_15[bit_index] = s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 0 && (in_14_ZERO[bit_index]) == 1 && (in_15_ZERO[bit_index]) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = ~(~in_13[IN_13_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_15[bit_index] = carry_zero;
    	  assign s_row_15[bit_index] = s_prime;
    end
    else if ((in_13_ZERO[bit_index]) == 1 && (in_14_ZERO[bit_index]) == 1 && (in_15_ZERO[bit_index]) == 1) begin : literal_7
    	  always @(in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_15[bit_index] = s_prime;
    	  assign s_row_15[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO(in_13_ZERO[bit_index]), .B_ZERO(in_14_ZERO[bit_index]), .C_ZERO(in_15_ZERO[bit_index])) cell_adder
      (in_13[IN_13_INDEX], in_14[IN_14_INDEX], in_15[IN_15_INDEX], s_row_15[bit_index], c_row_15[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_16
  localparam integer IN_16_INDEX = in_16_ZERO[bit_index] ? 0 : bit_index - $countones(in_16_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_16_ZERO);
  localparam integer IN_17_INDEX = in_17_ZERO[bit_index] ? 0 : bit_index - $countones(in_17_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_17_ZERO);
  localparam integer IN_18_INDEX = in_18_ZERO[bit_index] ? 0 : bit_index - $countones(in_18_ZERO & ({WORDLEN{1'b1}} >> (WORDLEN-bit_index))) + (|in_18_ZERO);
  if (FA_Row_16_A_NO_ONE[bit_index] || FA_Row_16_B_NO_ONE[bit_index] || FA_Row_16_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_16_A_NO_ONE[bit_index] && FA_Row_16_B_NO_ONE[bit_index] && FA_Row_16_C_NO_ONE[bit_index]) begin : no_one_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    if ((in_16_ZERO[bit_index]) == 0 && (in_17_ZERO[bit_index]) == 0 && (in_18_ZERO[bit_index]) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = in_16[IN_16_INDEX] | in_17[IN_17_INDEX];
    	    carry_2 = in_16[IN_16_INDEX] & in_17[IN_17_INDEX];
    	    carry_1 = in_18[IN_18_INDEX] & s_prime;
    	  end
    	  assign c_row_16[bit_index] = carry_1 | carry_2;
    	  assign s_row_16[bit_index] = in_18[IN_18_INDEX] | s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 1 && (in_17_ZERO[bit_index]) == 0 && (in_18_ZERO[bit_index]) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = ~(~in_17[IN_17_INDEX]);
    	    carry_1 = in_18[IN_18_INDEX] & s_prime;
    	  end
    	  assign c_row_16[bit_index] = carry_1;
    	  assign s_row_16[bit_index] = in_18[IN_18_INDEX] | s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 0 && (in_17_ZERO[bit_index]) == 1 && (in_18_ZERO[bit_index]) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = ~(~in_16[IN_16_INDEX]);
    	    carry_1 = in_18[IN_18_INDEX] & s_prime;
    	  end
    	  assign c_row_16[bit_index] = carry_1;
    	  assign s_row_16[bit_index] = in_18[IN_18_INDEX] | s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 1 && (in_17_ZERO[bit_index]) == 1 && (in_18_ZERO[bit_index]) == 0) begin : literal_3
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_16[bit_index] = s_prime;
    	  assign s_row_16[bit_index] = in_18[IN_18_INDEX] | s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 0 && (in_17_ZERO[bit_index]) == 0 && (in_18_ZERO[bit_index]) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = in_16[IN_16_INDEX] | in_17[IN_17_INDEX];
    	    carry_2 = in_16[IN_16_INDEX] & in_17[IN_17_INDEX];
    	  end
    	  assign c_row_16[bit_index] = carry_2;
    	  assign s_row_16[bit_index] = s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 1 && (in_17_ZERO[bit_index]) == 0 && (in_18_ZERO[bit_index]) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = ~(~in_17[IN_17_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_16[bit_index] = carry_zero;
    	  assign s_row_16[bit_index] = s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 0 && (in_17_ZERO[bit_index]) == 1 && (in_18_ZERO[bit_index]) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = ~(~in_16[IN_16_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_16[bit_index] = carry_zero;
    	  assign s_row_16[bit_index] = s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 1 && (in_17_ZERO[bit_index]) == 1 && (in_18_ZERO[bit_index]) == 1) begin : literal_7
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_16[bit_index] = s_prime;
    	  assign s_row_16[bit_index] = s_prime;
    end
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    if ((in_16_ZERO[bit_index]) == 0 && (in_17_ZERO[bit_index]) == 0 && (in_18_ZERO[bit_index]) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = in_16[IN_16_INDEX] ^ in_17[IN_17_INDEX];
    	    carry_2 = in_16[IN_16_INDEX] & in_17[IN_17_INDEX];
    	    carry_1 = in_18[IN_18_INDEX] & s_prime;
    	  end
    	  assign c_row_16[bit_index] = carry_1 | carry_2;
    	  assign s_row_16[bit_index] = in_18[IN_18_INDEX] ^ s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 1 && (in_17_ZERO[bit_index]) == 0 && (in_18_ZERO[bit_index]) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = ~(~in_17[IN_17_INDEX]);
    	    carry_1 = in_18[IN_18_INDEX] & s_prime;
    	  end
    	  assign c_row_16[bit_index] = carry_1;
    	  assign s_row_16[bit_index] = in_18[IN_18_INDEX] ^ s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 0 && (in_17_ZERO[bit_index]) == 1 && (in_18_ZERO[bit_index]) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = ~(~in_16[IN_16_INDEX]);
    	    carry_1 = in_18[IN_18_INDEX] & s_prime;
    	  end
    	  assign c_row_16[bit_index] = carry_1;
    	  assign s_row_16[bit_index] = in_18[IN_18_INDEX] ^ s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 1 && (in_17_ZERO[bit_index]) == 1 && (in_18_ZERO[bit_index]) == 0) begin : literal_3
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_16[bit_index] = s_prime;
    	  assign s_row_16[bit_index] = in_18[IN_18_INDEX] ^ s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 0 && (in_17_ZERO[bit_index]) == 0 && (in_18_ZERO[bit_index]) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = in_16[IN_16_INDEX] ^ in_17[IN_17_INDEX];
    	    carry_2 = in_16[IN_16_INDEX] & in_17[IN_17_INDEX];
    	  end
    	  assign c_row_16[bit_index] = carry_2;
    	  assign s_row_16[bit_index] = s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 1 && (in_17_ZERO[bit_index]) == 0 && (in_18_ZERO[bit_index]) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = ~(~in_17[IN_17_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_16[bit_index] = carry_zero;
    	  assign s_row_16[bit_index] = s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 0 && (in_17_ZERO[bit_index]) == 1 && (in_18_ZERO[bit_index]) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = ~(~in_16[IN_16_INDEX]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_16[bit_index] = carry_zero;
    	  assign s_row_16[bit_index] = s_prime;
    end
    else if ((in_16_ZERO[bit_index]) == 1 && (in_17_ZERO[bit_index]) == 1 && (in_18_ZERO[bit_index]) == 1) begin : literal_7
    	  always @(in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_16[bit_index] = s_prime;
    	  assign s_row_16[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO(in_16_ZERO[bit_index]), .B_ZERO(in_17_ZERO[bit_index]), .C_ZERO(in_18_ZERO[bit_index])) cell_adder
      (in_16[IN_16_INDEX], in_17[IN_17_INDEX], in_18[IN_18_INDEX], s_row_16[bit_index], c_row_16[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_21

  if (FA_Row_21_A_NO_ONE[bit_index] || FA_Row_21_B_NO_ONE[bit_index] || FA_Row_21_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_21_A_NO_ONE[bit_index] && FA_Row_21_B_NO_ONE[bit_index] && FA_Row_21_C_NO_ONE[bit_index]) begin : no_one_algebra
    assign s_row_21[bit_index] = 1'b0;
    assign c_row_21[bit_index] = 1'b0;
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_1 = ((bit_index == 0) ? 1'b0 : c_row_11[bit_index-1]);
    if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(s_row_11[bit_index], input_expression_1, s_row_12[bit_index]) begin
    	    s_prime = s_row_11[bit_index] ^ input_expression_1;
    	    carry_2 = s_row_11[bit_index] & input_expression_1;
    	    carry_1 = s_row_12[bit_index] & s_prime;
    	  end
    	  assign c_row_21[bit_index] = carry_1 | carry_2;
    	  assign s_row_21[bit_index] = s_row_12[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(s_row_11[bit_index], input_expression_1, s_row_12[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_1 = s_row_12[bit_index] & s_prime;
    	  end
    	  assign c_row_21[bit_index] = carry_1;
    	  assign s_row_21[bit_index] = s_row_12[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(s_row_11[bit_index], input_expression_1, s_row_12[bit_index]) begin
    	    s_prime = ~(~s_row_11[bit_index]);
    	    carry_1 = s_row_12[bit_index] & s_prime;
    	  end
    	  assign c_row_21[bit_index] = carry_1;
    	  assign s_row_21[bit_index] = s_row_12[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_3
    	  always @(s_row_11[bit_index], input_expression_1, s_row_12[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_21[bit_index] = s_prime;
    	  assign s_row_21[bit_index] = s_row_12[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(s_row_11[bit_index], input_expression_1, s_row_12[bit_index]) begin
    	    s_prime = s_row_11[bit_index] ^ input_expression_1;
    	    carry_2 = s_row_11[bit_index] & input_expression_1;
    	  end
    	  assign c_row_21[bit_index] = carry_2;
    	  assign s_row_21[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(s_row_11[bit_index], input_expression_1, s_row_12[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_21[bit_index] = carry_zero;
    	  assign s_row_21[bit_index] = s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(s_row_11[bit_index], input_expression_1, s_row_12[bit_index]) begin
    	    s_prime = ~(~s_row_11[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_21[bit_index] = carry_zero;
    	  assign s_row_21[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_7
    	  always @(s_row_11[bit_index], input_expression_1, s_row_12[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_21[bit_index] = s_prime;
    	  assign s_row_21[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO(1'b0), .B_ZERO((bit_index == 0)), .C_ZERO(1'b0)) cell_adder
      (s_row_11[bit_index], ((bit_index == 0) ? 1'b0 : c_row_11[bit_index-1]), s_row_12[bit_index], s_row_21[bit_index], c_row_21[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_22

  if (FA_Row_22_A_NO_ONE[bit_index] || FA_Row_22_B_NO_ONE[bit_index] || FA_Row_22_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_22_A_NO_ONE[bit_index] && FA_Row_22_B_NO_ONE[bit_index] && FA_Row_22_C_NO_ONE[bit_index]) begin : no_one_algebra
    assign s_row_22[bit_index] = 1'b0;
    assign c_row_22[bit_index] = 1'b0;
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_0 = ((bit_index == 0) ? 1'b0 : c_row_12[bit_index-1]);
    wire input_expression_2 = ((bit_index == 0) ? 1'b0 : c_row_13[bit_index-1]);
    if (((bit_index == 0)) == 0 && (1'b0) == 0 && ((bit_index == 0)) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(input_expression_0, s_row_13[bit_index], input_expression_2) begin
    	    s_prime = input_expression_0 ^ s_row_13[bit_index];
    	    carry_2 = input_expression_0 & s_row_13[bit_index];
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_22[bit_index] = carry_1 | carry_2;
    	  assign s_row_22[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 0 && ((bit_index == 0)) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(input_expression_0, s_row_13[bit_index], input_expression_2) begin
    	    s_prime = ~(~s_row_13[bit_index]);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_22[bit_index] = carry_1;
    	  assign s_row_22[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 1 && ((bit_index == 0)) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(input_expression_0, s_row_13[bit_index], input_expression_2) begin
    	    s_prime = ~(~input_expression_0);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_22[bit_index] = carry_1;
    	  assign s_row_22[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 1 && ((bit_index == 0)) == 0) begin : literal_3
    	  always @(input_expression_0, s_row_13[bit_index], input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_22[bit_index] = s_prime;
    	  assign s_row_22[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 0 && ((bit_index == 0)) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(input_expression_0, s_row_13[bit_index], input_expression_2) begin
    	    s_prime = input_expression_0 ^ s_row_13[bit_index];
    	    carry_2 = input_expression_0 & s_row_13[bit_index];
    	  end
    	  assign c_row_22[bit_index] = carry_2;
    	  assign s_row_22[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 0 && ((bit_index == 0)) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(input_expression_0, s_row_13[bit_index], input_expression_2) begin
    	    s_prime = ~(~s_row_13[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_22[bit_index] = carry_zero;
    	  assign s_row_22[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 1 && ((bit_index == 0)) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(input_expression_0, s_row_13[bit_index], input_expression_2) begin
    	    s_prime = ~(~input_expression_0);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_22[bit_index] = carry_zero;
    	  assign s_row_22[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 1 && ((bit_index == 0)) == 1) begin : literal_7
    	  always @(input_expression_0, s_row_13[bit_index], input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_22[bit_index] = s_prime;
    	  assign s_row_22[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO((bit_index == 0)), .B_ZERO(1'b0), .C_ZERO((bit_index == 0))) cell_adder
      (((bit_index == 0) ? 1'b0 : c_row_12[bit_index-1]), s_row_13[bit_index], ((bit_index == 0) ? 1'b0 : c_row_13[bit_index-1]), s_row_22[bit_index], c_row_22[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_23

  if (FA_Row_23_A_NO_ONE[bit_index] || FA_Row_23_B_NO_ONE[bit_index] || FA_Row_23_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_23_A_NO_ONE[bit_index] && FA_Row_23_B_NO_ONE[bit_index] && FA_Row_23_C_NO_ONE[bit_index]) begin : no_one_algebra
    assign s_row_23[bit_index] = 1'b0;
    assign c_row_23[bit_index] = 1'b0;
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_1 = ((bit_index == 0) ? 1'b0 : c_row_14[bit_index-1]);
    if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(s_row_14[bit_index], input_expression_1, s_row_15[bit_index]) begin
    	    s_prime = s_row_14[bit_index] ^ input_expression_1;
    	    carry_2 = s_row_14[bit_index] & input_expression_1;
    	    carry_1 = s_row_15[bit_index] & s_prime;
    	  end
    	  assign c_row_23[bit_index] = carry_1 | carry_2;
    	  assign s_row_23[bit_index] = s_row_15[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(s_row_14[bit_index], input_expression_1, s_row_15[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_1 = s_row_15[bit_index] & s_prime;
    	  end
    	  assign c_row_23[bit_index] = carry_1;
    	  assign s_row_23[bit_index] = s_row_15[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(s_row_14[bit_index], input_expression_1, s_row_15[bit_index]) begin
    	    s_prime = ~(~s_row_14[bit_index]);
    	    carry_1 = s_row_15[bit_index] & s_prime;
    	  end
    	  assign c_row_23[bit_index] = carry_1;
    	  assign s_row_23[bit_index] = s_row_15[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_3
    	  always @(s_row_14[bit_index], input_expression_1, s_row_15[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_23[bit_index] = s_prime;
    	  assign s_row_23[bit_index] = s_row_15[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(s_row_14[bit_index], input_expression_1, s_row_15[bit_index]) begin
    	    s_prime = s_row_14[bit_index] ^ input_expression_1;
    	    carry_2 = s_row_14[bit_index] & input_expression_1;
    	  end
    	  assign c_row_23[bit_index] = carry_2;
    	  assign s_row_23[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(s_row_14[bit_index], input_expression_1, s_row_15[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_23[bit_index] = carry_zero;
    	  assign s_row_23[bit_index] = s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(s_row_14[bit_index], input_expression_1, s_row_15[bit_index]) begin
    	    s_prime = ~(~s_row_14[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_23[bit_index] = carry_zero;
    	  assign s_row_23[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_7
    	  always @(s_row_14[bit_index], input_expression_1, s_row_15[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_23[bit_index] = s_prime;
    	  assign s_row_23[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO(1'b0), .B_ZERO((bit_index == 0)), .C_ZERO(1'b0)) cell_adder
      (s_row_14[bit_index], ((bit_index == 0) ? 1'b0 : c_row_14[bit_index-1]), s_row_15[bit_index], s_row_23[bit_index], c_row_23[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_24

  if (FA_Row_24_A_NO_ONE[bit_index] || FA_Row_24_B_NO_ONE[bit_index] || FA_Row_24_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_24_A_NO_ONE[bit_index] && FA_Row_24_B_NO_ONE[bit_index] && FA_Row_24_C_NO_ONE[bit_index]) begin : no_one_algebra
    assign s_row_24[bit_index] = 1'b0;
    assign c_row_24[bit_index] = 1'b0;
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_0 = ((bit_index == 0) ? 1'b0 : c_row_15[bit_index-1]);
    wire input_expression_2 = ((bit_index == 0) ? 1'b0 : c_row_16[bit_index-1]);
    if (((bit_index == 0)) == 0 && (1'b0) == 0 && ((bit_index == 0)) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(input_expression_0, s_row_16[bit_index], input_expression_2) begin
    	    s_prime = input_expression_0 ^ s_row_16[bit_index];
    	    carry_2 = input_expression_0 & s_row_16[bit_index];
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_24[bit_index] = carry_1 | carry_2;
    	  assign s_row_24[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 0 && ((bit_index == 0)) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(input_expression_0, s_row_16[bit_index], input_expression_2) begin
    	    s_prime = ~(~s_row_16[bit_index]);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_24[bit_index] = carry_1;
    	  assign s_row_24[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 1 && ((bit_index == 0)) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(input_expression_0, s_row_16[bit_index], input_expression_2) begin
    	    s_prime = ~(~input_expression_0);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_24[bit_index] = carry_1;
    	  assign s_row_24[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 1 && ((bit_index == 0)) == 0) begin : literal_3
    	  always @(input_expression_0, s_row_16[bit_index], input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_24[bit_index] = s_prime;
    	  assign s_row_24[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 0 && ((bit_index == 0)) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(input_expression_0, s_row_16[bit_index], input_expression_2) begin
    	    s_prime = input_expression_0 ^ s_row_16[bit_index];
    	    carry_2 = input_expression_0 & s_row_16[bit_index];
    	  end
    	  assign c_row_24[bit_index] = carry_2;
    	  assign s_row_24[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 0 && ((bit_index == 0)) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(input_expression_0, s_row_16[bit_index], input_expression_2) begin
    	    s_prime = ~(~s_row_16[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_24[bit_index] = carry_zero;
    	  assign s_row_24[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 1 && ((bit_index == 0)) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(input_expression_0, s_row_16[bit_index], input_expression_2) begin
    	    s_prime = ~(~input_expression_0);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_24[bit_index] = carry_zero;
    	  assign s_row_24[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 1 && ((bit_index == 0)) == 1) begin : literal_7
    	  always @(input_expression_0, s_row_16[bit_index], input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_24[bit_index] = s_prime;
    	  assign s_row_24[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO((bit_index == 0)), .B_ZERO(1'b0), .C_ZERO((bit_index == 0))) cell_adder
      (((bit_index == 0) ? 1'b0 : c_row_15[bit_index-1]), s_row_16[bit_index], ((bit_index == 0) ? 1'b0 : c_row_16[bit_index-1]), s_row_24[bit_index], c_row_24[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_31

  if (FA_Row_31_A_NO_ONE[bit_index] || FA_Row_31_B_NO_ONE[bit_index] || FA_Row_31_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_31_A_NO_ONE[bit_index] && FA_Row_31_B_NO_ONE[bit_index] && FA_Row_31_C_NO_ONE[bit_index]) begin : no_one_algebra
    assign s_row_31[bit_index] = 1'b0;
    assign c_row_31[bit_index] = 1'b0;
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_1 = ((bit_index == 0) ? 1'b0 : c_row_21[bit_index-1]);
    if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(s_row_21[bit_index], input_expression_1, s_row_22[bit_index]) begin
    	    s_prime = s_row_21[bit_index] ^ input_expression_1;
    	    carry_2 = s_row_21[bit_index] & input_expression_1;
    	    carry_1 = s_row_22[bit_index] & s_prime;
    	  end
    	  assign c_row_31[bit_index] = carry_1 | carry_2;
    	  assign s_row_31[bit_index] = s_row_22[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(s_row_21[bit_index], input_expression_1, s_row_22[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_1 = s_row_22[bit_index] & s_prime;
    	  end
    	  assign c_row_31[bit_index] = carry_1;
    	  assign s_row_31[bit_index] = s_row_22[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(s_row_21[bit_index], input_expression_1, s_row_22[bit_index]) begin
    	    s_prime = ~(~s_row_21[bit_index]);
    	    carry_1 = s_row_22[bit_index] & s_prime;
    	  end
    	  assign c_row_31[bit_index] = carry_1;
    	  assign s_row_31[bit_index] = s_row_22[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_3
    	  always @(s_row_21[bit_index], input_expression_1, s_row_22[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_31[bit_index] = s_prime;
    	  assign s_row_31[bit_index] = s_row_22[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(s_row_21[bit_index], input_expression_1, s_row_22[bit_index]) begin
    	    s_prime = s_row_21[bit_index] ^ input_expression_1;
    	    carry_2 = s_row_21[bit_index] & input_expression_1;
    	  end
    	  assign c_row_31[bit_index] = carry_2;
    	  assign s_row_31[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(s_row_21[bit_index], input_expression_1, s_row_22[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_31[bit_index] = carry_zero;
    	  assign s_row_31[bit_index] = s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(s_row_21[bit_index], input_expression_1, s_row_22[bit_index]) begin
    	    s_prime = ~(~s_row_21[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_31[bit_index] = carry_zero;
    	  assign s_row_31[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_7
    	  always @(s_row_21[bit_index], input_expression_1, s_row_22[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_31[bit_index] = s_prime;
    	  assign s_row_31[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO(1'b0), .B_ZERO((bit_index == 0)), .C_ZERO(1'b0)) cell_adder
      (s_row_21[bit_index], ((bit_index == 0) ? 1'b0 : c_row_21[bit_index-1]), s_row_22[bit_index], s_row_31[bit_index], c_row_31[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_32

  if (FA_Row_32_A_NO_ONE[bit_index] || FA_Row_32_B_NO_ONE[bit_index] || FA_Row_32_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_32_A_NO_ONE[bit_index] && FA_Row_32_B_NO_ONE[bit_index] && FA_Row_32_C_NO_ONE[bit_index]) begin : no_one_algebra
    assign s_row_32[bit_index] = 1'b0;
    assign c_row_32[bit_index] = 1'b0;
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_0 = ((bit_index == 0) ? 1'b0 : c_row_22[bit_index-1]);
    wire input_expression_2 = ((bit_index == 0) ? 1'b0 : c_row_23[bit_index-1]);
    if (((bit_index == 0)) == 0 && (1'b0) == 0 && ((bit_index == 0)) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(input_expression_0, s_row_23[bit_index], input_expression_2) begin
    	    s_prime = input_expression_0 ^ s_row_23[bit_index];
    	    carry_2 = input_expression_0 & s_row_23[bit_index];
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_32[bit_index] = carry_1 | carry_2;
    	  assign s_row_32[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 0 && ((bit_index == 0)) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(input_expression_0, s_row_23[bit_index], input_expression_2) begin
    	    s_prime = ~(~s_row_23[bit_index]);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_32[bit_index] = carry_1;
    	  assign s_row_32[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 1 && ((bit_index == 0)) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(input_expression_0, s_row_23[bit_index], input_expression_2) begin
    	    s_prime = ~(~input_expression_0);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_32[bit_index] = carry_1;
    	  assign s_row_32[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 1 && ((bit_index == 0)) == 0) begin : literal_3
    	  always @(input_expression_0, s_row_23[bit_index], input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_32[bit_index] = s_prime;
    	  assign s_row_32[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 0 && ((bit_index == 0)) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(input_expression_0, s_row_23[bit_index], input_expression_2) begin
    	    s_prime = input_expression_0 ^ s_row_23[bit_index];
    	    carry_2 = input_expression_0 & s_row_23[bit_index];
    	  end
    	  assign c_row_32[bit_index] = carry_2;
    	  assign s_row_32[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 0 && ((bit_index == 0)) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(input_expression_0, s_row_23[bit_index], input_expression_2) begin
    	    s_prime = ~(~s_row_23[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_32[bit_index] = carry_zero;
    	  assign s_row_32[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 1 && ((bit_index == 0)) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(input_expression_0, s_row_23[bit_index], input_expression_2) begin
    	    s_prime = ~(~input_expression_0);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_32[bit_index] = carry_zero;
    	  assign s_row_32[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 1 && ((bit_index == 0)) == 1) begin : literal_7
    	  always @(input_expression_0, s_row_23[bit_index], input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_32[bit_index] = s_prime;
    	  assign s_row_32[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO((bit_index == 0)), .B_ZERO(1'b0), .C_ZERO((bit_index == 0))) cell_adder
      (((bit_index == 0) ? 1'b0 : c_row_22[bit_index-1]), s_row_23[bit_index], ((bit_index == 0) ? 1'b0 : c_row_23[bit_index-1]), s_row_32[bit_index], c_row_32[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_41

  if (FA_Row_41_A_NO_ONE[bit_index] || FA_Row_41_B_NO_ONE[bit_index] || FA_Row_41_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_41_A_NO_ONE[bit_index] && FA_Row_41_B_NO_ONE[bit_index] && FA_Row_41_C_NO_ONE[bit_index]) begin : no_one_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_1 = ((bit_index == 0) ? 1'b0 : c_row_31_reg[bit_index-1]);
    if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = s_row_31_reg[bit_index] | input_expression_1;
    	    carry_2 = s_row_31_reg[bit_index] & input_expression_1;
    	    carry_1 = s_row_32_reg[bit_index] & s_prime;
    	  end
    	  assign c_row_41[bit_index] = carry_1 | carry_2;
    	  assign s_row_41[bit_index] = s_row_32_reg[bit_index] | s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_1 = s_row_32_reg[bit_index] & s_prime;
    	  end
    	  assign c_row_41[bit_index] = carry_1;
    	  assign s_row_41[bit_index] = s_row_32_reg[bit_index] | s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = ~(~s_row_31_reg[bit_index]);
    	    carry_1 = s_row_32_reg[bit_index] & s_prime;
    	  end
    	  assign c_row_41[bit_index] = carry_1;
    	  assign s_row_41[bit_index] = s_row_32_reg[bit_index] | s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_3
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_41[bit_index] = s_prime;
    	  assign s_row_41[bit_index] = s_row_32_reg[bit_index] | s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = s_row_31_reg[bit_index] | input_expression_1;
    	    carry_2 = s_row_31_reg[bit_index] & input_expression_1;
    	  end
    	  assign c_row_41[bit_index] = carry_2;
    	  assign s_row_41[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_41[bit_index] = carry_zero;
    	  assign s_row_41[bit_index] = s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = ~(~s_row_31_reg[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_41[bit_index] = carry_zero;
    	  assign s_row_41[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_7
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_41[bit_index] = s_prime;
    	  assign s_row_41[bit_index] = s_prime;
    end
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_1 = ((bit_index == 0) ? 1'b0 : c_row_31_reg[bit_index-1]);
    if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = s_row_31_reg[bit_index] ^ input_expression_1;
    	    carry_2 = s_row_31_reg[bit_index] & input_expression_1;
    	    carry_1 = s_row_32_reg[bit_index] & s_prime;
    	  end
    	  assign c_row_41[bit_index] = carry_1 | carry_2;
    	  assign s_row_41[bit_index] = s_row_32_reg[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_1 = s_row_32_reg[bit_index] & s_prime;
    	  end
    	  assign c_row_41[bit_index] = carry_1;
    	  assign s_row_41[bit_index] = s_row_32_reg[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = ~(~s_row_31_reg[bit_index]);
    	    carry_1 = s_row_32_reg[bit_index] & s_prime;
    	  end
    	  assign c_row_41[bit_index] = carry_1;
    	  assign s_row_41[bit_index] = s_row_32_reg[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_3
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_41[bit_index] = s_prime;
    	  assign s_row_41[bit_index] = s_row_32_reg[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = s_row_31_reg[bit_index] ^ input_expression_1;
    	    carry_2 = s_row_31_reg[bit_index] & input_expression_1;
    	  end
    	  assign c_row_41[bit_index] = carry_2;
    	  assign s_row_41[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_41[bit_index] = carry_zero;
    	  assign s_row_41[bit_index] = s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = ~(~s_row_31_reg[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_41[bit_index] = carry_zero;
    	  assign s_row_41[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_7
    	  always @(s_row_31_reg[bit_index], input_expression_1, s_row_32_reg[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_41[bit_index] = s_prime;
    	  assign s_row_41[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO(1'b0), .B_ZERO((bit_index == 0)), .C_ZERO(1'b0)) cell_adder
      (s_row_31_reg[bit_index], ((bit_index == 0) ? 1'b0 : c_row_31_reg[bit_index-1]), s_row_32_reg[bit_index], s_row_41[bit_index], c_row_41[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_42

  if (FA_Row_42_A_NO_ONE[bit_index] || FA_Row_42_B_NO_ONE[bit_index] || FA_Row_42_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_42_A_NO_ONE[bit_index] && FA_Row_42_B_NO_ONE[bit_index] && FA_Row_42_C_NO_ONE[bit_index]) begin : no_one_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_0 = ((bit_index == 0) ? 1'b0 : c_row_32_reg[bit_index-1]);
    wire input_expression_2 = ((bit_index == 0) ? 1'b0 : c_row_24_reg[bit_index-1]);
    if (((bit_index == 0)) == 0 && (1'b0) == 0 && ((bit_index == 0)) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = input_expression_0 | s_row_24_reg[bit_index];
    	    carry_2 = input_expression_0 & s_row_24_reg[bit_index];
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_42[bit_index] = carry_1 | carry_2;
    	  assign s_row_42[bit_index] = input_expression_2 | s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 0 && ((bit_index == 0)) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = ~(~s_row_24_reg[bit_index]);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_42[bit_index] = carry_1;
    	  assign s_row_42[bit_index] = input_expression_2 | s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 1 && ((bit_index == 0)) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = ~(~input_expression_0);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_42[bit_index] = carry_1;
    	  assign s_row_42[bit_index] = input_expression_2 | s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 1 && ((bit_index == 0)) == 0) begin : literal_3
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_42[bit_index] = s_prime;
    	  assign s_row_42[bit_index] = input_expression_2 | s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 0 && ((bit_index == 0)) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = input_expression_0 | s_row_24_reg[bit_index];
    	    carry_2 = input_expression_0 & s_row_24_reg[bit_index];
    	  end
    	  assign c_row_42[bit_index] = carry_2;
    	  assign s_row_42[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 0 && ((bit_index == 0)) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = ~(~s_row_24_reg[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_42[bit_index] = carry_zero;
    	  assign s_row_42[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 1 && ((bit_index == 0)) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = ~(~input_expression_0);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_42[bit_index] = carry_zero;
    	  assign s_row_42[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 1 && ((bit_index == 0)) == 1) begin : literal_7
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_42[bit_index] = s_prime;
    	  assign s_row_42[bit_index] = s_prime;
    end
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_0 = ((bit_index == 0) ? 1'b0 : c_row_32_reg[bit_index-1]);
    wire input_expression_2 = ((bit_index == 0) ? 1'b0 : c_row_24_reg[bit_index-1]);
    if (((bit_index == 0)) == 0 && (1'b0) == 0 && ((bit_index == 0)) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = input_expression_0 ^ s_row_24_reg[bit_index];
    	    carry_2 = input_expression_0 & s_row_24_reg[bit_index];
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_42[bit_index] = carry_1 | carry_2;
    	  assign s_row_42[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 0 && ((bit_index == 0)) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = ~(~s_row_24_reg[bit_index]);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_42[bit_index] = carry_1;
    	  assign s_row_42[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 1 && ((bit_index == 0)) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = ~(~input_expression_0);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_42[bit_index] = carry_1;
    	  assign s_row_42[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 1 && ((bit_index == 0)) == 0) begin : literal_3
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_42[bit_index] = s_prime;
    	  assign s_row_42[bit_index] = input_expression_2 ^ s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 0 && ((bit_index == 0)) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = input_expression_0 ^ s_row_24_reg[bit_index];
    	    carry_2 = input_expression_0 & s_row_24_reg[bit_index];
    	  end
    	  assign c_row_42[bit_index] = carry_2;
    	  assign s_row_42[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 0 && ((bit_index == 0)) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = ~(~s_row_24_reg[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_42[bit_index] = carry_zero;
    	  assign s_row_42[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 0 && (1'b0) == 1 && ((bit_index == 0)) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = ~(~input_expression_0);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_42[bit_index] = carry_zero;
    	  assign s_row_42[bit_index] = s_prime;
    end
    else if (((bit_index == 0)) == 1 && (1'b0) == 1 && ((bit_index == 0)) == 1) begin : literal_7
    	  always @(input_expression_0, s_row_24_reg[bit_index], input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_42[bit_index] = s_prime;
    	  assign s_row_42[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO((bit_index == 0)), .B_ZERO(1'b0), .C_ZERO((bit_index == 0))) cell_adder
      (((bit_index == 0) ? 1'b0 : c_row_32_reg[bit_index-1]), s_row_24_reg[bit_index], ((bit_index == 0) ? 1'b0 : c_row_24_reg[bit_index-1]), s_row_42[bit_index], c_row_42[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_5

  if (FA_Row_5_A_NO_ONE[bit_index] || FA_Row_5_B_NO_ONE[bit_index] || FA_Row_5_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_5_A_NO_ONE[bit_index] && FA_Row_5_B_NO_ONE[bit_index] && FA_Row_5_C_NO_ONE[bit_index]) begin : no_one_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_1 = ((bit_index == 0) ? 1'b0 : c_row_41[bit_index-1]);
    if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = s_row_41[bit_index] | input_expression_1;
    	    carry_2 = s_row_41[bit_index] & input_expression_1;
    	    carry_1 = s_row_42[bit_index] & s_prime;
    	  end
    	  assign c_row_5[bit_index] = carry_1 | carry_2;
    	  assign s_row_5[bit_index] = s_row_42[bit_index] | s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_1 = s_row_42[bit_index] & s_prime;
    	  end
    	  assign c_row_5[bit_index] = carry_1;
    	  assign s_row_5[bit_index] = s_row_42[bit_index] | s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = ~(~s_row_41[bit_index]);
    	    carry_1 = s_row_42[bit_index] & s_prime;
    	  end
    	  assign c_row_5[bit_index] = carry_1;
    	  assign s_row_5[bit_index] = s_row_42[bit_index] | s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_3
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_5[bit_index] = s_prime;
    	  assign s_row_5[bit_index] = s_row_42[bit_index] | s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = s_row_41[bit_index] | input_expression_1;
    	    carry_2 = s_row_41[bit_index] & input_expression_1;
    	  end
    	  assign c_row_5[bit_index] = carry_2;
    	  assign s_row_5[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_5[bit_index] = carry_zero;
    	  assign s_row_5[bit_index] = s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = ~(~s_row_41[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_5[bit_index] = carry_zero;
    	  assign s_row_5[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_7
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_5[bit_index] = s_prime;
    	  assign s_row_5[bit_index] = s_prime;
    end
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_1 = ((bit_index == 0) ? 1'b0 : c_row_41[bit_index-1]);
    if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = s_row_41[bit_index] ^ input_expression_1;
    	    carry_2 = s_row_41[bit_index] & input_expression_1;
    	    carry_1 = s_row_42[bit_index] & s_prime;
    	  end
    	  assign c_row_5[bit_index] = carry_1 | carry_2;
    	  assign s_row_5[bit_index] = s_row_42[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_1 = s_row_42[bit_index] & s_prime;
    	  end
    	  assign c_row_5[bit_index] = carry_1;
    	  assign s_row_5[bit_index] = s_row_42[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = ~(~s_row_41[bit_index]);
    	    carry_1 = s_row_42[bit_index] & s_prime;
    	  end
    	  assign c_row_5[bit_index] = carry_1;
    	  assign s_row_5[bit_index] = s_row_42[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 0) begin : literal_3
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_5[bit_index] = s_prime;
    	  assign s_row_5[bit_index] = s_row_42[bit_index] ^ s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = s_row_41[bit_index] ^ input_expression_1;
    	    carry_2 = s_row_41[bit_index] & input_expression_1;
    	  end
    	  assign c_row_5[bit_index] = carry_2;
    	  assign s_row_5[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && (1'b0) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_5[bit_index] = carry_zero;
    	  assign s_row_5[bit_index] = s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = ~(~s_row_41[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_5[bit_index] = carry_zero;
    	  assign s_row_5[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && (1'b0) == 1) begin : literal_7
    	  always @(s_row_41[bit_index], input_expression_1, s_row_42[bit_index]) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_5[bit_index] = s_prime;
    	  assign s_row_5[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO(1'b0), .B_ZERO((bit_index == 0)), .C_ZERO(1'b0)) cell_adder
      (s_row_41[bit_index], ((bit_index == 0) ? 1'b0 : c_row_41[bit_index-1]), s_row_42[bit_index], s_row_5[bit_index], c_row_5[bit_index]);
  end
end endgenerate
generate for (genvar bit_index=0; bit_index<WORDLEN; bit_index=bit_index+1) begin : FA_Row_6

  if (FA_Row_6_A_NO_ONE[bit_index] || FA_Row_6_B_NO_ONE[bit_index] || FA_Row_6_C_NO_ONE[bit_index]) begin : zero_cone
    if (FA_Row_6_A_NO_ONE[bit_index] && FA_Row_6_B_NO_ONE[bit_index] && FA_Row_6_C_NO_ONE[bit_index]) begin : no_one_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_1 = ((bit_index == 0) ? 1'b0 : c_row_5[bit_index-1]);
    wire input_expression_2 = ((bit_index == 0) ? 1'b0 : c_row_42[bit_index-1]);
    if ((1'b0) == 0 && ((bit_index == 0)) == 0 && ((bit_index == 0)) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = s_row_5[bit_index] | input_expression_1;
    	    carry_2 = s_row_5[bit_index] & input_expression_1;
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_6[bit_index] = carry_1 | carry_2;
    	  assign s_row_6[bit_index] = input_expression_2 | s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && ((bit_index == 0)) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_6[bit_index] = carry_1;
    	  assign s_row_6[bit_index] = input_expression_2 | s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && ((bit_index == 0)) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = ~(~s_row_5[bit_index]);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_6[bit_index] = carry_1;
    	  assign s_row_6[bit_index] = input_expression_2 | s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && ((bit_index == 0)) == 0) begin : literal_3
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_6[bit_index] = s_prime;
    	  assign s_row_6[bit_index] = input_expression_2 | s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 0 && ((bit_index == 0)) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = s_row_5[bit_index] | input_expression_1;
    	    carry_2 = s_row_5[bit_index] & input_expression_1;
    	  end
    	  assign c_row_6[bit_index] = carry_2;
    	  assign s_row_6[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && ((bit_index == 0)) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_6[bit_index] = carry_zero;
    	  assign s_row_6[bit_index] = s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && ((bit_index == 0)) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = ~(~s_row_5[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_6[bit_index] = carry_zero;
    	  assign s_row_6[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && ((bit_index == 0)) == 1) begin : literal_7
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_6[bit_index] = s_prime;
    	  assign s_row_6[bit_index] = s_prime;
    end
    end else begin : unchanged_algebra
    // Net-port aliases are substituted; no state or input event is removed.
    reg s_prime;
    wire input_expression_1 = ((bit_index == 0) ? 1'b0 : c_row_5[bit_index-1]);
    wire input_expression_2 = ((bit_index == 0) ? 1'b0 : c_row_42[bit_index-1]);
    if ((1'b0) == 0 && ((bit_index == 0)) == 0 && ((bit_index == 0)) == 0) begin : literal_0
    	  reg carry_1, carry_2;
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = s_row_5[bit_index] ^ input_expression_1;
    	    carry_2 = s_row_5[bit_index] & input_expression_1;
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_6[bit_index] = carry_1 | carry_2;
    	  assign s_row_6[bit_index] = input_expression_2 ^ s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && ((bit_index == 0)) == 0) begin : literal_1
    	  reg carry_1;
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_6[bit_index] = carry_1;
    	  assign s_row_6[bit_index] = input_expression_2 ^ s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && ((bit_index == 0)) == 0) begin : literal_2
    	  reg carry_1;
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = ~(~s_row_5[bit_index]);
    	    carry_1 = input_expression_2 & s_prime;
    	  end
    	  assign c_row_6[bit_index] = carry_1;
    	  assign s_row_6[bit_index] = input_expression_2 ^ s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && ((bit_index == 0)) == 0) begin : literal_3
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_6[bit_index] = s_prime;
    	  assign s_row_6[bit_index] = input_expression_2 ^ s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 0 && ((bit_index == 0)) == 1) begin : literal_4
    	  reg carry_2;
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = s_row_5[bit_index] ^ input_expression_1;
    	    carry_2 = s_row_5[bit_index] & input_expression_1;
    	  end
    	  assign c_row_6[bit_index] = carry_2;
    	  assign s_row_6[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 0 && ((bit_index == 0)) == 1) begin : literal_5
    	  reg carry_zero;
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = ~(~input_expression_1);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_6[bit_index] = carry_zero;
    	  assign s_row_6[bit_index] = s_prime;
    end
    else if ((1'b0) == 0 && ((bit_index == 0)) == 1 && ((bit_index == 0)) == 1) begin : literal_6
    	  reg carry_zero;
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = ~(~s_row_5[bit_index]);
    	    carry_zero = 1'b0;
    	  end
    	  assign c_row_6[bit_index] = carry_zero;
    	  assign s_row_6[bit_index] = s_prime;
    end
    else if ((1'b0) == 1 && ((bit_index == 0)) == 1 && ((bit_index == 0)) == 1) begin : literal_7
    	  always @(s_row_5[bit_index], input_expression_1, input_expression_2) begin
    	    s_prime = 1'b0;
    	  end
    	  assign c_row_6[bit_index] = s_prime;
    	  assign s_row_6[bit_index] = s_prime;
    end
    end
  end else begin : general_cell
    full_adder #(.A_ZERO(1'b0), .B_ZERO((bit_index == 0)), .C_ZERO((bit_index == 0))) cell_adder
      (s_row_5[bit_index], ((bit_index == 0) ? 1'b0 : c_row_5[bit_index-1]), ((bit_index == 0) ? 1'b0 : c_row_42[bit_index-1]), s_row_6[bit_index], c_row_6[bit_index]);
  end
end endgenerate

	// CPA
	wire [WORDLEN-1:0] cpa_carry;
	/*full_adder CPA [WORDLEN-1:0] (s_row_6, {c_row_6[WORDLEN-2:0], 1'b0}, {cpa_carry[WORDLEN-2:0], 1'b0}, out, cpa_carry);*/
    assign out = s_row_6 + {c_row_6[WORDLEN-2:0], 1'b0};

	`ifdef FORMAL 
		assert property((in_1 + in_2 + in_3 + in_4 + in_5 + in_6 + in_7 + in_8 + in_9 + in_10 + in_11 + in_12 + in_13 + in_14 + in_15 + in_16 + in_17 + in_18) == out);
	`endif


endmodule
