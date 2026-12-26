//# f
module t (input clk, input [15:0] a, output logic [31:0] o); logic [7:0] x; assign x = a[7:0]; sub u(a, o); endmodule
module sub (input [15:0] a, output [31:0] o); assign o = t.x + 1; endmodule
