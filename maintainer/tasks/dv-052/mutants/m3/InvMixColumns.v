module InvMixColumns(
    input clk,
    input rst,
    input [127:0] data_in,
    output [127:0] data_out
);

    //각 행렬 곱셉의 항을 저장할 128bit register 
    //결과값은 term_0 ^ term_1 ^ term_2 ^ term_3 로 계산
    reg [127:0] term_0;
    reg [127:0] term_1;
    reg [127:0] term_2;
    reg [127:0] term_3;
    // Galois Field (GF(2^8))에서의 곱셈 함수 function으로 정의 
    function [7:0] gmul_0e;
        input [7:0] mi;
        begin
            gmul_0e[0] = ^{mi[5], mi[6], mi[7]};
            gmul_0e[1] = ^{mi[0], mi[5], mi[6], mi[7], mi[6], mi[7]};
            gmul_0e[2] = ^{mi[0], mi[1], mi[6], mi[7], mi[7]};
            gmul_0e[3] = ^{mi[0], mi[1], mi[2], mi[5], mi[6], mi[7], mi[7]};
            gmul_0e[4] = ^{mi[1], mi[2], mi[3], mi[5], mi[6], mi[7], mi[6], mi[7]};
            gmul_0e[5] = ^{mi[2], mi[3], mi[4], mi[6], mi[7], mi[7]};
            gmul_0e[6] = ^{mi[3], mi[4], mi[5], mi[7]};
            gmul_0e[7] = ^{mi[4], mi[5], mi[6]};
        end
    endfunction
    function [7:0] gmul_0b;
        input [7:0] mi;
        begin
            gmul_0b[0] = ^{mi[0], mi[5], mi[7]};
            gmul_0b[1] = ^{mi[0], mi[1], mi[5], mi[7], mi[6]};
            gmul_0b[2] = ^{mi[1], mi[2], mi[6], mi[7]};
            gmul_0b[3] = ^{mi[0], mi[2], mi[3], mi[5], mi[7], mi[7]};
            gmul_0b[4] = ^{mi[1], mi[3], mi[4], mi[5], mi[7], mi[6]};
            gmul_0b[5] = ^{mi[2], mi[4], mi[5], mi[6], mi[7]};
            gmul_0b[6] = ^{mi[3], mi[5], mi[6], mi[7]};
            gmul_0b[7] = ^{mi[4], mi[6], mi[7]};
        end
    endfunction
    function [7:0] gmul_0d;
        input [7:0] mi;
        begin
            gmul_0d[0] = ^{mi[0], mi[5], mi[6]};
            gmul_0d[1] = ^{mi[1], mi[5], mi[6], mi[6], mi[7]};
            gmul_0d[2] = ^{mi[0], mi[2], mi[6], mi[7], mi[7]};
            gmul_0d[3] = ^{mi[0], mi[1], mi[3], mi[5], mi[6], mi[7]};
            gmul_0d[4] = ^{mi[1], mi[2], mi[4], mi[5], mi[6], mi[6], mi[7]};
            gmul_0d[5] = ^{mi[2], mi[3], mi[5], mi[6], mi[7], mi[7]};
            gmul_0d[6] = ^{mi[3], mi[4], mi[6], mi[7]};
            gmul_0d[7] = ^{mi[4], mi[5], mi[7]};
        end
    endfunction
    function [7:0] gmul_09;
        input [7:0] mi;
        begin
            gmul_09[0] = ^{mi[0], mi[5]};
            gmul_09[1] = ^{mi[1], mi[5], mi[6]};
            gmul_09[2] = ^{mi[2], mi[6], mi[7]};
            gmul_09[3] = ^{mi[0], mi[3], mi[5], mi[7]};
            gmul_09[4] = ^{mi[1], mi[4], mi[5], mi[6]};
            gmul_09[5] = ^{mi[2], mi[5], mi[6], mi[7]};
            gmul_09[6] = ^{mi[3], mi[6], mi[7]};
            gmul_09[7] = ^{mi[4], mi[7]};
        end
    endfunction
    // clock의 rising edge에서 연산 수행 1 cycle 발생 
    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            term_0 <= 128'd0;
            term_1 <= 128'd0;
            term_2 <= 128'd0;
            term_3 <= 128'd0;
        end else begin
            //Colunm 0연산 
            term_0[127:120] <= gmul_0e(data_in[127:120]); term_1[127:120] <= gmul_0b(data_in[119:112]); 
            term_2[127:120] <= gmul_0d(data_in[111:104]); term_3[127:120] <= gmul_09(data_in[103:96]);
            
         
            term_0[119:112] <= gmul_09(data_in[127:120]); term_1[119:112] <= gmul_0e(data_in[119:112]);
            term_2[119:112] <= gmul_0b(data_in[111:104]); term_3[119:112] <= gmul_0d(data_in[103:96]);
            
     
            term_0[111:104] <= gmul_0d(data_in[127:120]); term_1[111:104] <= gmul_09(data_in[119:112]);
            term_2[111:104] <= gmul_0e(data_in[111:104]); term_3[111:104] <= gmul_0b(data_in[103:96]);

        
            term_0[103:96]  <= gmul_0b(data_in[127:120]); term_1[103:96]  <= gmul_0d(data_in[119:112]);
            term_2[103:96]  <= gmul_09(data_in[111:104]); term_3[103:96]  <= gmul_0e(data_in[103:96]);
            //Colunm 1연산 
            term_0[95:88]   <= gmul_0e(data_in[95:88]); term_1[95:88]   <= gmul_0b(data_in[87:80]);
            term_2[95:88]   <= gmul_0d(data_in[79:72]); term_3[95:88]   <= gmul_09(data_in[71:64]);

   
            term_0[87:80]   <= gmul_09(data_in[95:88]); term_1[87:80]   <= gmul_0e(data_in[87:80]);
            term_2[87:80]   <= gmul_0b(data_in[79:72]); term_3[87:80]   <= gmul_0d(data_in[71:64]);

      
            term_0[79:72]   <= gmul_0d(data_in[95:88]); term_1[79:72]   <= gmul_09(data_in[87:80]);
            term_2[79:72]   <= gmul_0e(data_in[79:72]); term_3[79:72]   <= gmul_0b(data_in[71:64]);

   
            term_0[71:64]   <= gmul_0b(data_in[95:88]); term_1[71:64]   <= gmul_0d(data_in[87:80]);
            term_2[71:64]   <= gmul_09(data_in[79:72]); term_3[71:64]   <= gmul_0e(data_in[71:64]);

            //Colunm 2연산 
            term_0[63:56]   <= gmul_0e(data_in[63:56]); term_1[63:56]   <= gmul_0b(data_in[55:48]);
            term_2[63:56]   <= gmul_0d(data_in[47:40]); term_3[63:56]   <= gmul_09(data_in[39:32]);


            term_0[55:48]   <= gmul_09(data_in[63:56]); term_1[55:48]   <= gmul_0e(data_in[55:48]);
            term_2[55:48]   <= gmul_0b(data_in[47:40]); term_3[55:48]   <= gmul_0d(data_in[39:32]);

         
            term_0[47:40]   <= gmul_0d(data_in[63:56]); term_1[47:40]   <= gmul_09(data_in[55:48]);
            term_2[47:40]   <= gmul_0e(data_in[47:40]); term_3[47:40]   <= gmul_0b(data_in[39:32]);

        
            term_0[39:32]   <= gmul_0b(data_in[63:56]); term_1[39:32]   <= gmul_0d(data_in[55:48]);
            term_2[39:32]   <= gmul_09(data_in[47:40]); term_3[39:32]   <= gmul_0e(data_in[39:32]);

            //Colunm 3연산 
            term_0[31:24]   <= gmul_0e(data_in[31:24]); term_1[31:24]   <= gmul_0b(data_in[23:16]);
            term_2[31:24]   <= gmul_0d(data_in[15:8]); term_3[31:24]   <= gmul_09(data_in[7:0]);

 
            term_0[23:16]   <= gmul_09(data_in[31:24]); term_1[23:16]   <= gmul_0e(data_in[23:16]);
            term_2[23:16]   <= gmul_0b(data_in[15:8]); term_3[23:16]   <= gmul_0d(data_in[7:0]);

          
            term_0[15:8]    <= gmul_0d(data_in[31:24]); term_1[15:8]    <= gmul_09(data_in[23:16]);
            term_2[15:8]    <= gmul_0e(data_in[15:8]); term_3[15:8]    <= gmul_0b(data_in[7:0]);

 
            term_0[7:0]     <= gmul_0b(data_in[31:24]); term_1[7:0]     <= gmul_0d(data_in[23:16]);
            term_2[7:0]     <= gmul_09(data_in[15:8]); term_3[7:0]     <= gmul_0e(data_in[7:0]);
        end
    end
    //최종결과 연산 
    assign data_out = term_0 ^ term_1 ^ term_2 ^ term_3;

endmodule