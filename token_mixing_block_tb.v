`timescale 1ns / 1ps

module tb_token_mixer_block;

    // 參數設定
    parameter HID_DIM    = 128;
    parameter PATCH_DIM  = 64;
    parameter TOKEN_DIM  = 64;

    // DUT I/O
    reg clk;
    reg rst;
    reg valid_in;
    reg [16*HID_DIM*PATCH_DIM-1:0] x_in_flat;
    // 輸入記憶體（展開為一維後轉二維）
    reg signed [15:0] x_input_flat [0:HID_DIM*PATCH_DIM-1];
    reg signed [15:0] x_input      [0:HID_DIM-1][0:PATCH_DIM-1];
    wire done_out;
    wire [16*HID_DIM*PATCH_DIM-1:0] y_out_flat;

    integer i, j;

    // DUT 實例化
    token_mixer_block #(
        .HID_DIM(HID_DIM),
        .PATCH_DIM(PATCH_DIM),
        .TOKEN_DIM(TOKEN_DIM)
    ) dut (
        .clk(clk),
        .rst(rst),
        .valid_in(valid_in),
        .x_in_flat(x_in_flat),
        .done_out(done_out),
        .y_out_flat(y_out_flat)
    );

    // 時鐘產生
    initial clk = 0;
    always #5 clk = ~clk;

    // 將 flat vector 展平並寫入 .mem 檔案
    reg [15:0] y_mem [0:HID_DIM*PATCH_DIM-1];

    initial begin
        // 載入輸入資料
        $readmemh("test_1.mem", x_input_flat);

        // 展開為二維
        for (i = 0; i < HID_DIM; i = i + 1)
            for (j = 0; j < PATCH_DIM; j = j + 1)
                x_input[i][j] = x_input_flat[i*PATCH_DIM + j];

        // 顯示輸入資料
        $display("=== Input Values ===");
        for (i = 0; i < 4; i = i + 1) //hid_dim
            for (j = 0; j < 4; j = j + 1) //PATCH_DIM
                $display("x_in[%0d][%0d] = %h", i, j, x_input[i][j]);
                
        // 封裝成 flat bus
        for (i = 0; i < HID_DIM; i = i + 1)
            for (j = 0; j < PATCH_DIM; j = j + 1)
                x_in_flat[(i*PATCH_DIM + j)*16 +: 16] = x_input[i][j];
        // 初始化
        rst = 1;
        valid_in = 0;
        #20;
        rst = 0;
                
        #10;
        valid_in = 1;
        #10;
        valid_in = 0;

        // 等待完成訊號
        wait (done_out);
        #10;

        // 展平輸出並寫入檔案
        for (j = 0; j < HID_DIM*PATCH_DIM; j = j + 1) begin
            y_mem[j] = y_out_flat[j*16 +: 16];
        end
        $writememh("tb_token_mixer_out.mem", y_mem);

        #20;
        $display("=== Dense Output ===");
            for (i = 0; i < HID_DIM; i = i + 1) begin
                for (j = 0; j < PATCH_DIM; j = j + 1) begin
                    $display("y_out[%0d][%0d] = %h", i, j, y_mem[i*PATCH_DIM + j]);
                end
            end
                
        $finish;
    end

endmodule
