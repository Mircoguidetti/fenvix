module s(input [1:0] a, output [1:0] b); assign b = ~a; endmodule
module t(input clk, input [3:0] x, output [3:0] z); wire [3:0] w; s u(x[1:0], w[3:2]); s v(x[3:2], w[1:0]); reg [3:0] m; always @(posedge clk) m <= w; assign z = m;  endmodule
