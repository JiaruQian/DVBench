module programCounter(
    input clk,
    input rst,
    input [5:0] PC_Next,
    output reg [5:0] PC
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            PC <= 32'b0;
        else
            PC <= PC_Next;
    end
endmodule