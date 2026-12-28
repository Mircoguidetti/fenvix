// l9 value and posedge
module s(input [3:0] a, output [3:0] q); assign q = ~a; endmodule
module t(input clk, input [3:0] a, output [7:0] y, output reg [3:0] n); logic [7:0] v = 8'h31; s u(a, v[3:0]); always @(posedge v[0]) n <= n + 1; always @(posedge v[4]) n <= 0; assign y = v; endmodule
