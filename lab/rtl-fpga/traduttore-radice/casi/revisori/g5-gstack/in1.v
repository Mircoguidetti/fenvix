module t(input clk, input rst, input [3:0] x, output [3:0] y, output [3:0] z);
reg [3:0] q = 4'd3; initial q = 4'd5; reg [3:0] p = 4'd9;
always @(posedge clk) begin if (x[0]) q <= x; p <= p + q; end
assign y = q; assign z = p;
endmodule
