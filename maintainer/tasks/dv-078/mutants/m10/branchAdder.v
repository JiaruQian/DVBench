module branchAdder(
    input  [5:0] PC,
    input  [3:0] imm,
    output [5:0] branchTarget
);
    assign branchTarget = PC + imm;
endmodule