module main_control(
    input  wire [4:0] opcode,
    output reg RegWrite,
    output reg ALUSrc,
    output reg Branch,
    output reg Jump,
    output reg Jalr,
    output reg Lui,
    output reg [1:0] ALUOp
);

    localparam OP_RTYPE  = 5'b01100;
    localparam OP_ITYPE  = 5'b00100;
    localparam OP_LOAD   = 5'b00000;
    localparam OP_STORE  = 5'b01000;
    localparam OP_BRANCH = 5'b11000;
    localparam OP_JAL    = 5'b11011;
    localparam OP_JALR   = 5'b11001;
    localparam OP_LUI    = 5'b01101;

    always @(*) begin
        RegWrite = 1'b0;
        ALUSrc   = 1'b0;
        Branch   = 1'b0;
        Jump     = 1'b0;
        Jalr     = 1'b0;
        Lui      = 1'b0;
        ALUOp    = 2'b00;

        case (opcode)

            OP_ITYPE: begin
                RegWrite = 1'b1;
                ALUSrc   = 1'b1;
                ALUOp    = 2'b11;
            end



            OP_BRANCH: begin
                Branch   = 1'b1;
                ALUSrc   = 1'b0;
                ALUOp    = 2'b01;
            end

            OP_JAL: begin
                RegWrite = 1'b1;
                Jump     = 1'b1;
            end

            OP_JALR: begin
                RegWrite = 1'b1;
                Jalr     = 1'b1;
                ALUSrc   = 1'b1;
                ALUOp    = 2'b00;
            end

            OP_LUI: begin
                RegWrite = 1'b1;
                Lui      = 1'b1;
            end

            default: begin end
        endcase
    end
endmodule