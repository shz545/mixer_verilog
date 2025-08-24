`timescale 1ns / 1ps

module token_dense_1 #(
    parameter HID_DIM   = 128, //channel,hid_dim
    parameter IN_PATCH  = 64, //num_patch
    parameter OUT_PATCH = 64  //token_DIM
)(
    input  wire clk,
    input  wire rst,
    input  wire [HID_DIM*IN_PATCH*16-1:0] x_vec,
    output reg  [HID_DIM*OUT_PATCH*16-1:0] y_out_flat
);

    reg signed [15:0] kernel [0:OUT_PATCH-1][0:IN_PATCH-1];
    reg signed [15:0] bias   [0:OUT_PATCH-1];

    // 顯示權重與偏差
    integer i, j, k;
    initial begin
        $readmemh("D:/vivado_project/test_project_1/test_project_1.srcs/sources_1/import/kernel/MixerBlock_0_token_mixing_Dense_1_kernel.mem", kernel);
        $readmemh("D:/vivado_project/test_project_1/test_project_1.srcs/sources_1/import/kernel/MixerBlock_0_token_mixing_Dense_1_bias.mem", bias);
        
        $display("=== dense_1 Kernel Weights ===");
        for (j = 0; j < 16; j = j + 1) begin
            for (k = 0; k < 16; k = k + 1) begin
                $write("kernel[%2d][%2d]=%h %d  \t", j, k, kernel[j][k], kernel[j][k]);
                if ((k+1) % 16 == 0) $display(""); // 每 4 個換行
            end
        end

        $display("=== dense_1 Bias Values ===");
        for (i = 0; i < 16; i = i + 1)
            $display("B[%2d] = %d", i, bias[i]);
    end

    // 中間變數
    reg signed [15:0] x_in   [0:HID_DIM-1][0:IN_PATCH-1];
    reg signed [15:0] y_out  [0:HID_DIM-1][0:OUT_PATCH-1];
    reg signed [31:0] acc;
    reg signed [31:0] temp_mul;
    reg signed [31:0] acc_bias;
    reg signed [31:0] shifted;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < HID_DIM; i = i + 1)
                for (j = 0; j < OUT_PATCH; j = j + 1)
                    y_out_flat[(i*OUT_PATCH + j)*16 +: 16] <= 16'sd0;
        end else begin
            // 拆解輸入 flat bus
            for (i = 0; i < HID_DIM; i = i + 1) begin
                for (j = 0; j < IN_PATCH; j = j + 1) begin
                    x_in[i][j] = x_vec[(i*IN_PATCH + j)*16 +: 16];
                end
            end
    
            // Dense 計算
            $display("=== Computing dense_1 y_out ===");
            for (i = 0; i < HID_DIM; i = i + 1) begin
                for (j = 0; j < OUT_PATCH; j = j + 1) begin
                    acc = 0;
                    for (k = 0; k < IN_PATCH; k = k + 1) begin
                        temp_mul = x_in[i][k] * kernel[k][j];
                        acc = acc + temp_mul;
                        if (i == 0 && j == 1 && k < 64) begin
                            $display("x_in[%0d][%0d] * kernel[%0d][%0d] = %d * %d = %d --> acc = %d",
                                     i, k, k, j, x_in[i][k], kernel[k][j], temp_mul, acc);
                        end
                    end
                    acc_bias = acc + {{16{bias[j][15]}}, bias[j]};
                    shifted = acc_bias >>> 8;
                    y_out[i][j] = shifted[15:0];
                    if (i == 0 && j == 1) begin
                        $display("  acc + bias[%0d] = %d + %d = %d", j, acc, bias[j], acc_bias);
                        $display("  Final y_out[%0d][%0d] = %d >>> 8 = %h %d\n", i, j, acc_bias, y_out[i][j], y_out[i][j]);
                    end
                end
            end
    
            // 組合輸出 flat bus
            for (i = 0; i < HID_DIM; i = i + 1) begin
                for (j = 0; j < OUT_PATCH; j = j + 1) begin
                    y_out_flat[(i*OUT_PATCH + j)*16 +: 16] <= y_out[i][j];
                end
            end
        end
    end

endmodule