`include "parameters.vh"


module iwb_stage #(
    parameter WIDTH = `WIDTH 
)(
    input wire    [WIDTH - 1 : 0]                  i_iwb_alu_out         ,
    input wire    [2:0]                            i_iwb_rf_wb_src_ctrl  ,
    input wire    [WIDTH - 1 : 0]                  i_iwb_r_mem           ,               

    output reg    [`WIDTH - 1 : 0]                 o_iwb_wb_data  

    );
    



    always @(*) begin
        case (i_iwb_rf_wb_src_ctrl)

            3'b000 :    o_iwb_wb_data   <=  i_iwb_alu_out; 
            
            3'b001 :    o_iwb_wb_data   <=  i_iwb_r_mem; 
            
            default :   o_iwb_wb_data   <=  'b0;  

        endcase 
    end

    

endmodule 