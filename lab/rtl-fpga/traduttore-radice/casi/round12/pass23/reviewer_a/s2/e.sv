//# e
module t (input clk, input [15:0] a, output logic [31:0] o); logic [7:0] x; assign x = a[7:0]; always_comb begin: b o[15:8] = x; begin: c logic [7:0] x; x = 3; o[7:0] = x; o[31:16] = b.c.x; end end endmodule
