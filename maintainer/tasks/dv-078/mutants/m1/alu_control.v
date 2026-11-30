`timescale 1ns / 1ps
module alu_control(
    input  wire [1:0] ALUOp,
    input  wire [2:0] funct3,
    output reg  [1:0] ALUControl
);
    always @(*) begin
        case (ALUOp)
            2'b00: ALUControl = 2'b00;   // ADD  (LOAD / STORE address calc)

            2'b01: ALUControl = 2'b01;   // SUB  (BRANCH comparison)

            2'b11: begin                   // I-type arithmetic (ADDI, ANDI, ORI...)
                case (funct3)
                    3'b000: ALUControl = 2'b00;  // ADDI
                    3'b100: ALUControl = 2'b10;  // XORI
                    3'b101: ALUControl = 2'b11;  // SRLI
                    default: ALUControl = 2'b00;
                endcase
            end

            default: ALUControl = 2'b00;
        endcase
    end
endmodule