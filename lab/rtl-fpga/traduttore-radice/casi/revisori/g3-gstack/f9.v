module s(input clk, input rst_n, input [3:0] x, output y, output reg [1:0] l); reg r1 = 0; assign y = r1;
 always @(posedge clk or negedge rst_n) if (!rst_n) r1 <= 1; else begin r1 <= r1 + 1; l <= x[1:0]; end endmodule
module t(input clk, input rst_n, input [3:0] x, output y); s u(.clk(clk), .rst_n(rst_n), .x(x), .y(y), .l()); endmodule
