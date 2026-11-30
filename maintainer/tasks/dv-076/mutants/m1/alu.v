
`include "parameters.vh"


module alu #(
    parameter WIDTH  = `WIDTH
)(
    input wire [3:0] i_alu_ctrl, 

    input wire signed [WIDTH - 1 : 0]      i_op_0,    
    input wire signed [WIDTH - 1 : 0]      i_op_1,    
    output reg [WIDTH - 1 : 0]      o_alu_out,    
    output wire                      o_zero    
);

    assign  o_zero = ~|o_alu_out;

    always @(*) begin
        case (i_alu_ctrl)

            // Arithmatic Operation  
            4'b00_00:              o_alu_out <= {(i_op_0[31:16] + i_op_1[31:16]), (i_op_0[15:0] + i_op_1[15:0])};                       //ADD  
            

            // Shift Operation 
            
            // Logical Operation 

            default : o_alu_out <= 'b0; 
        
        endcase 
    end

endmodule