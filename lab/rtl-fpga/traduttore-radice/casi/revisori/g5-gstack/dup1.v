module t(input clk, input [7:0] x, output [7:0] y, output [7:0] z);
reg [7:0] a, b;
always @(posedge clk) begin a <= x; b <= x; end
assign y = a; assign z = b + 8'd1;
endmodule
