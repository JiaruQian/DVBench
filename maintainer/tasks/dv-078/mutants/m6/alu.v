`timescale 1ns / 1ps
module alu(
    input  [6:0] A,
    input  [6:0] B,
    input  [1:0]  ALUControl,
    output reg [7:0] ALUResult,
    output Zero
);

always @(*) begin
    case (ALUControl)
        2'b00: ALUResult = A + B;              // ADD
        2'b01: ALUResult = A - B;              // SUB
        2'b10: ALUResult = A ^ B;              // XOR
        2'b11: ALUResult = A >> B[4:0];        // SRL
        
        default: ALUResult = 32'd0;
        
    endcase
end

assign Zero = (ALUResult == 32'd0);

endmodule