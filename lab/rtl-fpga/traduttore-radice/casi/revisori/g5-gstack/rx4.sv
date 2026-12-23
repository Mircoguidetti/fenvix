module t(input clk, input rst, input scan, input [3:0] x, output logic [3:0] y);
localparam logic SCAN = 0; logic ar; assign ar = SCAN ? scan : rst;
always_ff @(posedge clk or negedge ar) if (!ar) y <= 3; else y <= y + x;
endmodule
