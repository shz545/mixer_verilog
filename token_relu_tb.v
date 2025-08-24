module token_relu_block #(
    parameter DATA_WIDTH = 16,
    parameter HID_DIM    = 128,
    parameter OUT_PATCH  = 64
)(
    input  wire clk,
    input  wire rst,
    input  wire valid_in,
    input  wire [HID_DIM*OUT_PATCH*DATA_WIDTH-1:0] x_in_flat,
    output reg  [HID_DIM*OUT_PATCH*DATA_WIDTH-1:0] y_out_flat,
    output reg  done_out
);

    localparam NUM_ELEMS = HID_DIM * OUT_PATCH;

    reg signed [DATA_WIDTH-1:0] x_reg [0:NUM_ELEMS-1];
    reg signed [DATA_WIDTH-1:0] y_reg [0:NUM_ELEMS-1];

    integer i;
    
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            done_out   <= 0;
            y_out_flat <= 0;
        end else if (valid_in) begin
            $display("=== ReLU Input & Output ===");
            for (i = 0; i < 64; i = i + 1) begin
                x_reg[i] = x_in_flat[i*DATA_WIDTH +: DATA_WIDTH];
                y_reg[i] = (x_reg[i][DATA_WIDTH-1] == 1'b1) ? 16'd0 : x_reg[i];
                y_out_flat[i*DATA_WIDTH +: DATA_WIDTH] <= y_reg[i];
            
                // 顯示輸入與輸出
                $display("x_in[%0d] = %d --> y_out[%0d] = %d", i, x_reg[i], i, y_reg[i]);
            end
            done_out <= 1;
        end else begin
            done_out <= 0;
        end
    end
endmodule