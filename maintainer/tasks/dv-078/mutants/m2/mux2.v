module mux2(
    input [6:0] in0,
    input [6:0] in1,
    input select,
    output [6:0] out
);
    assign out = select ? in1 : in0;
endmodule