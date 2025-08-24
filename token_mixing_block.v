`timescale 1ns / 1ps

module token_mixer_block #(
    parameter HID_DIM   = 128,
    parameter PATCH_DIM = 64,
    parameter TOKEN_DIM = 64
)(
    input  wire clk,
    input  wire rst,
    input  wire valid_in,
    input  wire [HID_DIM*PATCH_DIM*16-1:0] x_in_flat,
    output wire [HID_DIM*PATCH_DIM*16-1:0] y_out_flat,
    output reg done_out
);

    // 中間訊號
    wire [HID_DIM*TOKEN_DIM*16-1:0] dense0_out;
    wire [HID_DIM*TOKEN_DIM*16-1:0] relu_out;
    wire relu_done;

    // 第一層 Dense
    token_dense_0 #(
        .HID_DIM(HID_DIM),
        .IN_PATCH(PATCH_DIM),
        .OUT_PATCH(TOKEN_DIM)
    ) dense_0 (
        .clk(clk),
        .rst(rst),
        .x_vec(x_in_flat),
        .y_out_flat(dense0_out)
    );

    // ReLU Block
    token_relu_block #(
        .HID_DIM(HID_DIM),
        .OUT_PATCH(TOKEN_DIM)
    ) relu (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),  // 你可以改成 dense0_done_out，如果有控制訊號
        .x_in_flat(dense0_out),
        .y_out_flat(relu_out),
        .done_out(relu_done)
    );

    // 第二層 Dense
    token_dense_1 #(
        .HID_DIM(HID_DIM),
        .IN_PATCH(TOKEN_DIM),
        .OUT_PATCH(PATCH_DIM)
    ) dense_1 (
        .clk(clk),
        .rst(rst),
        .x_vec(relu_out),
        .y_out_flat(y_out_flat)
    );

    always @(posedge clk or posedge rst) begin
        if (rst)
            done_out <= 0;
        else
            done_out <= relu_done;
    end

endmodule