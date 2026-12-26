//# g
module x1(input [7:0] a, output [7:0] o); wire [7:0] u = a + 1; assign o = u; endmodule
module t (input clk, input [15:0] a, output logic [31:0] o); wire [7:0] y; x1 x1(a[7:0], y); logic [7:0] u; assign u = x1.u + 2; generate begin: z x1 u(a[15:8], o[15:8]); assign o[7:0] = u.u; end endgenerate assign o[31:16] = u; endmodule
