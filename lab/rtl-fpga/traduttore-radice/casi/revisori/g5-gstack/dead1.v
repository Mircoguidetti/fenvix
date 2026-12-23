module t(input clk, input rst_n, input [3:0] x, output [3:0] y);
 reg [3:0] q = 4'd3, d1, d2; wire rst = ~rst_n; assign y = q;
 always @(posedge clk or posedge rst) if (rst) begin q <= 4'd9; d1 <= 0; d2 <= 0; end else begin q <= x; d1 <= x; d2 <= d1; end
endmodule
