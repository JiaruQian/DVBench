`timescale 1ns / 1ps
module immGen(
    input wire [31:2] instruction,
    output reg [5:0] Imm
);

wire [4:0] opcode = instruction[6:2];

always @(*) begin
    case (opcode)
        // I-type: ADDI, LOAD, JALR
        5'b00100,
        5'b11001:
            Imm = {{20{instruction[31]}}, instruction[31:20]};

        // B-type
        5'b11000:
            Imm = {{19{instruction[31]}},
                   instruction[31],
                   instruction[7],
                   instruction[30:25],
                   instruction[11:8],
                   1'b0};

        // U-type : LUI
        5'b01101:
            Imm = {instruction[31:12], 12'b0};

        // J-type : JAL
        5'b11011:
            Imm = {{11{instruction[31]}},
                   instruction[31],
                   instruction[19:12],
                   instruction[20],
                   instruction[30:21],
                   1'b0};

        default:
            Imm = 32'b0;
    endcase
end

endmodule