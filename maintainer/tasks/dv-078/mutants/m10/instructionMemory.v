`timescale 1ns / 1ps
module instructionMemory #(
    parameter MEMFILE = ""
)(
    input  [5:0] instAddress,
    output reg [31:2] instruction
);

    reg [7:0] memory [0:255];

    integer byte_index;
    initial begin
        for (byte_index = 0; byte_index < 256; byte_index = byte_index + 1)
            memory[byte_index] = 8'h00;
        if (MEMFILE != "")
            $readmemh(MEMFILE, memory);
    end

    always @(*) begin
        instruction = {
            memory[{instAddress,2'b00} + 3],
            memory[{instAddress,2'b00} + 2],
            memory[{instAddress,2'b00} + 1],
            memory[{instAddress,2'b00} + 0]
        } >> 2;
    end

endmodule
