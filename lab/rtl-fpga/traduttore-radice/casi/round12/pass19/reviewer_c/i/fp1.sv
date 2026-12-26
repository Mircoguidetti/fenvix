module s(input [3:0] cfg, output [3:0] y); assign y = ~cfg; endmodule
module t(input [11:0] a, input [3:0] b, output [7:0] q, output [3:0] y);
wire [11:0] cfg = a; assign q = cfg[11:4] + cfg[15:8];
s u(4'd3, y);
endmodule
