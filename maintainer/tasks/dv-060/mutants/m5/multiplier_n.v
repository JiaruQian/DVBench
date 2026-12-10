`timescale 1ns / 1ps
module multiplier #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [N-1:0] B,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed(B);
                if (A[N-1] == 0 && B[N-1] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B[N-1] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * B;
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B[N-1] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~B + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B[N-1] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = B * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~B + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_1_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [1:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_1_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [0:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_2_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [6:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[4], B_packed[2], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[6] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[6] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[4], B_packed[2], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[6] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[4], B_packed[2], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[6] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[4], B_packed[2], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[4], B_packed[2], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_2_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [6:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[2], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[3] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[3] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[2], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[3] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[2], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[3] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[2], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[2], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_3_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [4:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_3_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [4:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[0], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[0], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[0], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[0], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[0], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_4_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [6:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[4], B_packed[5], B_packed[1], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[3] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[3] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[4], B_packed[5], B_packed[1], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[3] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[4], B_packed[5], B_packed[1], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[3] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[4], B_packed[5], B_packed[1], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[4], B_packed[5], B_packed[1], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_4_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [7:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[7], B_packed[2], B_packed[6], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[7], B_packed[2], B_packed[6], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[7], B_packed[2], B_packed[6], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[7], B_packed[2], B_packed[6], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[7], B_packed[2], B_packed[6], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_5_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [2:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_5_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [2:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_6_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [6:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[2], B_packed[0], B_packed[4], B_packed[3], B_packed[1], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[6] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[6] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[2], B_packed[0], B_packed[4], B_packed[3], B_packed[1], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[6] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[2], B_packed[0], B_packed[4], B_packed[3], B_packed[1], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[6] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[2], B_packed[0], B_packed[4], B_packed[3], B_packed[1], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[2], B_packed[0], B_packed[4], B_packed[3], B_packed[1], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_6_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [6:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[6], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[6], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[6], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[6], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[6], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_7_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [4:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[4], B_packed[0], B_packed[3], B_packed[1], B_packed[0], B_packed[2], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[2] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[2] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[4], B_packed[0], B_packed[3], B_packed[1], B_packed[0], B_packed[2], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[2] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[4], B_packed[0], B_packed[3], B_packed[1], B_packed[0], B_packed[2], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[2] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[4], B_packed[0], B_packed[3], B_packed[1], B_packed[0], B_packed[2], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[4], B_packed[0], B_packed[3], B_packed[1], B_packed[0], B_packed[2], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_7_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [4:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_8_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [5:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[5], B_packed[1], B_packed[3], B_packed[0], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[2] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[2] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[5], B_packed[1], B_packed[3], B_packed[0], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[2] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[5], B_packed[1], B_packed[3], B_packed[0], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[2] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[5], B_packed[1], B_packed[3], B_packed[0], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[5], B_packed[1], B_packed[3], B_packed[0], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_8_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [6:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[0], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[6] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[6] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[0], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[6] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[0], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[6] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[0], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[0], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_9_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [1:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_9_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [1:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_10_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [5:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[5], B_packed[1], B_packed[2], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[5], B_packed[1], B_packed[2], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[5], B_packed[1], B_packed[2], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[5], B_packed[1], B_packed[2], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[5], B_packed[1], B_packed[2], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_10_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [6:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[0], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[6] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[6] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[0], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[6] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[0], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[6] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[0], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[0], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_11_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [4:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[4], B_packed[2], B_packed[0], B_packed[3], B_packed[2], B_packed[1], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[1] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[1] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[4], B_packed[2], B_packed[0], B_packed[3], B_packed[2], B_packed[1], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[1] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[4], B_packed[2], B_packed[0], B_packed[3], B_packed[2], B_packed[1], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[1] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[4], B_packed[2], B_packed[0], B_packed[3], B_packed[2], B_packed[1], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[4], B_packed[2], B_packed[0], B_packed[3], B_packed[2], B_packed[1], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_11_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [4:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[1], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_12_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [6:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[0], B_packed[4], B_packed[1], B_packed[3], B_packed[2], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[6] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[6] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[0], B_packed[4], B_packed[1], B_packed[3], B_packed[2], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[6] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[0], B_packed[4], B_packed[1], B_packed[3], B_packed[2], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[6] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[0], B_packed[4], B_packed[1], B_packed[3], B_packed[2], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[6], B_packed[5], B_packed[0], B_packed[4], B_packed[1], B_packed[3], B_packed[2], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_12_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [6:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[6], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[6], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[6], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[6], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[6], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_13_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [2:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[2], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[1] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[1] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[2], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[1] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[2], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[1] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[2], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[2], B_packed[0], B_packed[1], B_packed[0], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_13_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [2:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[2], B_packed[1], B_packed[0], B_packed[1], B_packed[1], B_packed[0], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_14_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [6:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[4], B_packed[0], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[3] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[3] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[4], B_packed[0], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[3] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[4], B_packed[0], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[3] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[4], B_packed[0], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[4], B_packed[0], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_14_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [7:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[7], B_packed[2], B_packed[6], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[7], B_packed[2], B_packed[6], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[7], B_packed[2], B_packed[6], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[7], B_packed[2], B_packed[6], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[7], B_packed[2], B_packed[6], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_15_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [4:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[4], B_packed[0], B_packed[2], B_packed[0], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]});
                if (A[N-1] == 0 && B_packed[1] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[1] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[4], B_packed[0], B_packed[2], B_packed[0], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[1] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[4], B_packed[0], B_packed[2], B_packed[0], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[1] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[4], B_packed[0], B_packed[2], B_packed[0], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[1], B_packed[4], B_packed[0], B_packed[2], B_packed[0], B_packed[3], B_packed[2], B_packed[1], B_packed[0], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_15_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [4:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[0], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[0] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[0] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[0], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[0] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[0], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[0] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[0], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[0], B_packed[4], B_packed[2], B_packed[1], B_packed[3], B_packed[2], B_packed[0], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_16_r #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [5:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[5], B_packed[1], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[2] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[2] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[5], B_packed[1], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[2] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[5], B_packed[1], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[2] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[5], B_packed[1], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[2], B_packed[5], B_packed[1], B_packed[3], B_packed[1], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule

`timescale 1ns / 1ps
module multiplier_compact_b2_16_i #(
    parameter Q = 8,
    parameter N = 16
)(
    input clk,
    input rst,
    input [N-1:0] A,
    input [6:0] B_packed,
    output reg [N-1:0] C
);
    // The released profile uses N=16,Q=8. Signed division truncates toward zero,
    // exactly matching sign-magnitude multiplication followed by truncation.
    // Unknown operands produce an unknown product and unknown output.
    generate if (N == 16 && Q == 8) begin : fixed_profile
        reg signed [2*N-1:0] product;
        always @(negedge clk or posedge rst) begin
            if (rst) begin
                C = 0;
                product = 0;
            end else begin
                product = $signed(A) * $signed({B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[2], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]});
                if (A[N-1] == 0 && B_packed[3] == 0)
                    C = product[N - 1 + Q:Q+1];
                else
                    C = product / (64'sd1 << Q);
            end
        end
    end else begin : original_parameter_behavior
    reg [2*N-1:0]   P;
    reg [N-1:0]     temp1;
    reg [N-1:0]     temp2;
    reg [N-1:0]     temp3;

    always @ (negedge clk or posedge rst ) begin
    if(rst) begin
        C     = 0;
        P     = 0;
        temp1 = 0;
        temp2 = 0;
        temp3 = 0;
    end
    else begin
        if(A[N-1] == 0 && B_packed[3] == 0) begin
            // (+ve, +ve) case
            // make a normal multiplication operation
            // the output will be ready in the next cycle
            temp1 = 0;
            temp2 = 0;
            temp3 = 0;
            P     = A * {B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[2], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]};
            C     = P[N - 1 + Q:Q+1];
        end
        else if(A[N-1] == 0 && B_packed[3] == 1) begin
            // (+ve, -ve) case
            // 2's compelemnt will be taken for the second
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp1   = 0;
            temp2   = ~{B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[2], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            P       = A * temp2;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else if(A[N-1] == 1 && B_packed[3] == 0) begin
            // (-ve, +ve) case
            // 2's compelemnt will be taken for the first
            // the output will be ready in the next cycle
            // the result will be negative
            // need to take the 2's compelemnt again to the result
            temp2   = 0;
            temp1   = ~A + 1'b1;
            P       = {B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[2], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} * temp1;
            temp3   = P[N - 1 + Q:Q];
            C       = ~temp3 + 1'b1;
        end
        else begin
            // (-ve, -ve) case
            // 2's compelemnt will be taken for the first and the second
            // the output will be ready in the next cycle
            // the result will be positive and not need to take
            // 2's compelemnt for the result
            temp1   = ~A + 1'b1;
            temp2   = ~{B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[3], B_packed[6], B_packed[2], B_packed[1], B_packed[5], B_packed[4], B_packed[3], B_packed[2], B_packed[1], B_packed[0]} + 1'b1;
            temp3   = 0;
            P       = temp2 * temp1;
            C       = P[N - 1 + Q:Q];
        end
    end
    end

    end endgenerate
endmodule
