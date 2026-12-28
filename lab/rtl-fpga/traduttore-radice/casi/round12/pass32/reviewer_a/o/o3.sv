// o3 output with a value two copies one connected to a register with reset value
module s(input clk, input rst, input [3:0] a, output logic [3:0] q); always_ff @(posedge clk or negedge rst) if (!rst) q <= 4'd9; else q <= a; endmodule
module t(input clk, input rst, input [3:0] a, output [3:0] y, z); logic [3:0] v = 4'd9, w = 4'd9; s u(clk, rst, a, v); s x(clk, rst, ~a, w); assign y = v; assign z = w; endmodule
