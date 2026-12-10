// Copyright 2014-2018 ETH Zurich and University of Bologna.
// Copyright and related rights are licensed under the Solderpad Hardware
// License, Version 0.51 (the “License”); you may not use this file except in
// compliance with the License. You may obtain a copy of the License at
// http://solderpad.org/licenses/SHL-0.51. Unless required by applicable law
// or agreed to in writing, software, hardware and materials distributed under
// this License is distributed on an “AS IS” BASIS, WITHOUT WARRANTIES OR
// CONDITIONS OF ANY KIND, either express or implied. See the License for the
// specific language governing permissions and limitations under the License.

// Davide Rossi <davide.rossi@unibo.it>

module timer_unit_counter_presc #(parameter int COUNT_WIDTH = 32, parameter bit WRITABLE = 1)
  (
   input               clk_i,
   input               rst_ni,

   input               write_counter_i,
   input        [COUNT_WIDTH-1:0] counter_value_i,

   input               reset_count_i,
   input               enable_count_i,
   input        [COUNT_WIDTH-1:0] compare_value_i,

   output logic [COUNT_WIDTH-1:0] counter_value_o,
   output logic        target_reached_o
   );

   logic [COUNT_WIDTH-1:0]        s_count, s_count_reg;

   generate if (WRITABLE) begin : writable_counter
   // COUNTER
   always_comb
   begin
     s_count = s_count_reg;

     // start counting
     if ( reset_count_i == 1 || target_reached_o==1)
       s_count = 0;
     else
     begin
        if (write_counter_i == 1) // OVERWRITE COUNTER
           s_count = counter_value_i;
        else
        begin
             if ( enable_count_i == 1 )
               s_count = s_count_reg + 1;
        end
     end
   end

   end else begin : read_only_prescaler
     // Native timer connection has no write path. Keep the original
     // procedural priority and four-state if semantics.
     always_comb begin
       s_count = s_count_reg;
       if (reset_count_i == 1 || target_reached_o == 1)
         s_count = 0;
       else if (enable_count_i == 1)
         s_count = s_count_reg + 1;
     end
   end endgenerate

   always_ff@(posedge clk_i, negedge rst_ni)
   begin
      if (rst_ni == 0)
         s_count_reg <= 0;
      else
         s_count_reg <= s_count;
   end

   // COMPARATOR
   always_ff@(posedge clk_i, negedge rst_ni)
   begin
      if (rst_ni == 0)
         target_reached_o <= 1'b0;
      else
         if ( s_count >= compare_value_i && enable_count_i )
            target_reached_o <= 1'b1;
         else
            target_reached_o <= 1'b0;
   end

   assign counter_value_o = s_count_reg;

endmodule
