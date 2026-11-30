//        Copyright 2019 NaplesPU
//   
//   	 
//   Redistribution and use in source and binary forms, with or without modification,
//   are permitted provided that the following conditions are met:
//   
//   1. Redistributions of source code must retain the above copyright notice,
//      this list of conditions and the following disclaimer.
//   
//   2. Redistributions in binary form must reproduce the above copyright notice,
//      this list of conditions and the following disclaimer in the documentation
//      and/or other materials provided with the distribution.
//   
//   3. Neither the name of the copyright holder nor the names of its contributors
//      may be used to endorse or promote products derived from this software
//      without specific prior written permission.
//   
//      
//   THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
//   ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
//   WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED.
//   IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT,
//   INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING,
//   BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
//   DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF
//   LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE
//   OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED
//   OF THE POSSIBILITY OF SUCH DAMAGE.

`timescale 1ns / 1ps
module idx_to_oh #(
	parameter NUM_SIGNALS = 4,
	parameter DIRECTION = "LSB0",
	parameter INDEX_WIDTH = $clog2(NUM_SIGNALS),
	parameter STATIC_INDEX_ENABLE = 0,
	parameter [INDEX_WIDTH-1:0] STATIC_INDEX = 0
) (
	input        [INDEX_WIDTH - 1:0] index,
	output logic [NUM_SIGNALS - 1:0] one_hot
);

	genvar i;
	generate
		for (i = 0; i < NUM_SIGNALS; i++) begin
			if (STATIC_INDEX_ENABLE) begin : fixed_index
				if ((DIRECTION == "LSB0") ? (STATIC_INDEX == i) : (STATIC_INDEX == (NUM_SIGNALS-1-i))) begin
					assign one_hot[i] = 1'b1;
				end else begin
					assign one_hot[i] = 1'b0;
				end
			end else if (DIRECTION == "LSB0") begin
				assign one_hot[i] = index == i;
			end else begin
				assign one_hot[i] = index == (NUM_SIGNALS-1-i);
			end
		end
	endgenerate

endmodule
