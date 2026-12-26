module c0(input clk, input [3:0] a, b, output [15:0] o); assign o = 8'(a + b); endmodule
module c1(input clk, input signed [3:0] a, b, output [15:0] o); assign o = 8'(a - b); endmodule
module c2(input clk, input signed [3:0] a, b, output [15:0] o); assign o = 8'(~a); endmodule
module c3(input clk, input [3:0] a, b, output [15:0] o); typedef logic [7:0] b_t; assign o = b_t'(a + b); endmodule
module c4(input clk, input [3:0] a, b, output [15:0] o); assign o = 8'(a << 2); endmodule
module c5(input clk, input [3:0] a, b, output [15:0] o); assign o = int'(a - b); endmodule
module d0(input clk, output [15:0] o, p, q); assign o = 8'(4'hf + 4'h1); wire [3:0] a = 4'hf, b = 4'h1; assign p = 8'(a + b); localparam X = 8'(4'hf + 4'h1); assign q = X; endmodule
