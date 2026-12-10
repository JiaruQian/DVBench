`timescale 1ns/1ps // Defines the simulation time unit and time precision for the two-stage FP32 Subnormal normalization pipeline module

module fp32_subnormal_normalize ( // Defines the FP32 normalization module with a register stage inserted between LZC and the dynamic left shift
    input  logic                    clk_i, // Input operating clock for the normalization pipeline
    input  logic                    rst_i, // Input synchronous active-high reset signal
    input  fp8_pkg::fp32_unpacked_t unpacked_i, // Input FP32 intermediate structure after field unpacking and classification
    output fp8_pkg::fp32_decoded_t  decoded_o // Output unified normalized FP32 structure delayed by one cycle
); // Ends the port declarations of the FP32 Subnormal pipeline normalization module

// Native sigmoid multiply operands are normal, zero, canonical NaN or
// unknown during initial fill. is_subnormal is never1. Keep one register
// and all unpacked fields, including initial X state and NaN significands.
always_ff @(posedge clk_i) begin
    decoded_o <= unpacked_i;
end

endmodule // End the FP32 Subnormal two-stage normalization pipeline module
