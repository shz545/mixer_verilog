`timescale 1ns / 1ps

module token_dense_0_tb;

    parameter HID_DIM   = 128;
    parameter IN_PATCH  = 64;
    parameter OUT_PATCH = 64;

    localparam IN_VEC_WIDTH  = HID_DIM * IN_PATCH * 16;
    localparam OUT_VEC_WIDTH = HID_DIM * OUT_PATCH * 16;

    reg  clk;
    reg  rst;
    reg  [IN_VEC_WIDTH-1:0]  x_vec;
    wire [OUT_VEC_WIDTH-1:0] y_out_flat;

    // DUT 實例化
    token_dense_0 #(
        .HID_DIM(HID_DIM),
        .IN_PATCH(IN_PATCH),
        .OUT_PATCH(OUT_PATCH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .x_vec(x_vec),
        .y_out_flat(y_out_flat)
    );

    // 輸入記憶體（展開為一維後轉二維）
    reg signed [15:0] x_input_flat [0:HID_DIM*IN_PATCH-1];
    reg signed [15:0] x_input      [0:HID_DIM-1][0:IN_PATCH-1];

    integer i, j;

    // Clock 產生器
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $display("<<<<< Testbench Start >>>>>");

        // Reset pulse
        rst = 1;
        #10;
        rst = 0;

        // 載入輸入資料
        $readmemh("test_1.mem", x_input_flat);

        // 展開為二維
        for (i = 0; i < HID_DIM; i = i + 1)
            for (j = 0; j < IN_PATCH; j = j + 1)
                x_input[i][j] = x_input_flat[i*IN_PATCH + j];

        // 顯示輸入資料
        $display("=== Input Values ===");
        for (i = 0; i < 4; i = i + 1)
            for (j = 0; j < 4; j = j + 1)
                $display("x_in[%0d][%0d] = %h", i, j, x_input[i][j]);

        // 封裝成 flat bus
        for (i = 0; i < HID_DIM; i = i + 1)
            for (j = 0; j < IN_PATCH; j = j + 1)
                x_vec[(i*IN_PATCH + j)*16 +: 16] = x_input[i][j];

        // 等待 combinational logic 穩定
        #20;
        $display("=== Dense Output ===");
        for (i = 0; i < 1; i = i + 1)
            for (j = 0; j < OUT_PATCH; j = j + 1)
                $display("y_out[%0d][%0d] = %h", i, j, y_out_flat[(i*OUT_PATCH + j)*16 +: 16]);
        $display("<<<<< Testbench End >>>>>");

        $finish;
    end

endmodule