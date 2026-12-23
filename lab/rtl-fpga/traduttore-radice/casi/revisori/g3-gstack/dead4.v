module s(input clk, input rst, input [3:0] x, output [3:0] y, output [3:0] z);
 reg [3:0] q = 4'd3, d1; assign y = q; assign z = d1;
 always @(posedge clk or posedge rst) if (rst) begin q <= 4'd9; d1 <= 0; end else begin q <= x; d1 <= x; end
endmodule
module t(input clk, input rst_n, input [3:0] x, output [3:0] y); s u(.clk(clk),.rst(~rst_n),.x(x),.y(y),.z()); endmodule
