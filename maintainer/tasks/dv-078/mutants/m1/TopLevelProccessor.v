`timescale 1ns / 1ps

module TopLevelProcessor #(
    parameter MEMFILE = ""
)(
    input  wire clk,
    input  wire rst
);

    // Instruction Fetch
    wire [5:0] PC;
    wire [5:0] PC_Next;
    wire [5:0] PC_add4;
    wire [5:0] branchTarget;
    wire [31:2] instruction;

    // Decode
    wire [5:0] Imm;
    wire [6:0] readdata1;
    wire [6:0] readdata2;

    // Control Signals
    wire RegWrite;
    wire ALUSrc;
    wire Branch;
    wire Jump;
    wire Jalr;
    wire Lui;
    wire [1:0] ALUOp;
    wire [1:0] ALUControl;

    // Execute
    wire [6:0] ALU_B;
    wire [7:0] ALUResult;
    wire Zero;
    wire PCSrc;

    // Debug register-number wires
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [4:0] rd;

    assign rs1 = instruction[19:15];
    assign rs2 = instruction[24:20];
    assign rd  = instruction[11:7];

    // Branch debug / decision wires
    wire branch_beq;
    wire branch_blt;
    wire branch_bge;
    wire branch_taken;

    // Writeback
    wire [31:0] WriteData;

    // INSTRUCTION FETCH
    //hold current add
    programCounter pc_reg (
        .clk(clk),
        .rst(rst),
        .PC_Next(PC_Next),
        .PC(PC)
    );
     // reads inst sititng at that add
    instructionMemory #(
        .MEMFILE(MEMFILE)
    ) imem (
        .instAddress(PC),
        .instruction(instruction)
    );
    
    //calc pc+4
    pcAdder pc_adder (
        .PC(PC),
        .PC_add4(PC_add4)
    );
    // add pc+imm to get jump ki destination
    branchAdder branch_adder (
        .PC(PC),
        .imm(Imm[5:2]),
        .branchTarget(branchTarget)
    );

    // Branch type decode
    //flags for konsi branch inst hai
    assign branch_beq = (instruction[14:12] == 3'b000);
    assign branch_blt = (instruction[14:12] == 3'b100);
    assign branch_bge = (instruction[14:12] == 3'b101);

    // Final branch decision
    //checks flag and condition
    //beq, jump when rs1==rs2 blt whne < and bge whne >
    assign branch_taken =
        (branch_beq && (readdata1 == readdata2)) ||
        (branch_blt && ($signed({1'b0,readdata1}) <  $signed({1'b0,readdata2}))) ||
        (branch_bge && ($signed({1'b0,readdata1}) >= $signed({1'b0,readdata2})));

    assign PCSrc = Branch & branch_taken; //if this 1 then pc goes to branch target not next line

    // jal or bracnhc taken, jump to pc+imm
    // jalr, jump to rs1+imm
    // else pc+4
    assign PC_Next = Jalr ? ALUResult[7:2] :
                     ((Jump || PCSrc) ? branchTarget : PC_add4);

    // DECODE
    //loops at opcode and goves control signals
    main_control main_ctrl (
        .opcode(instruction[6:2]),
        .RegWrite(RegWrite),
        .ALUSrc(ALUSrc),
        .Branch(Branch),
        .Jump(Jump),
        .Jalr(Jalr),
        .Lui(Lui),
        .ALUOp(ALUOp)
    );
    
    //reads rs1 and rs2
    registerfile regfile (
        .clk(clk),
        .rst(rst),
        .WriteEnable(RegWrite),
        .rs1(instruction[19:15]),
        .rs2(instruction[24:20]),
        .rd(instruction[11:7]),
        .WriteData(WriteData[6:0]),
        .readdata1(readdata1),
        .readdata2(readdata2)
    );
    
    //extracts imm val based on inst
    immGen imm_gen (
        .instruction(instruction),
        .Imm(Imm)
    );

    // EXECUTE
    //figs out which alu op to run
    alu_control alu_ctrl (
        .ALUOp(ALUOp),
        .funct3(instruction[14:12]),
        
        .ALUControl(ALUControl)
    );
    
    //picks bw imm or rs2
    mux2 alu_mux (
        .in0(readdata2),
        .in1({1'b0,Imm}),
        .select(ALUSrc),
        .out(ALU_B)
    );
    
    //math calc
    alu alu_unit (
        .A(readdata1),
        .B(ALU_B),
        .ALUControl(ALUControl),
        .ALUResult(ALUResult),
        .Zero(Zero)
    );

    // WRITEBACK
    //picks final val, if lui use imm, if jalor jalr save pc+4, if load use mem data, else alureuslt
    //goe sback to reg file
    assign WriteData = Lui ? {instruction[31:12],12'b0} :
                       ((Jump || Jalr) ? {PC_add4,2'b00} : {{24{ALUResult[7]}}, ALUResult});

endmodule