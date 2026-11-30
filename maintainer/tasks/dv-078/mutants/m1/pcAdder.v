module pcAdder(
    input  [5:0] PC,
    output [5:0] PC_add4
);
    assign PC_add4 = PC + 6'd1;
endmodule