interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u16(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] w; always @* w = 8'h3c; assign y = w ^ d; endmodule
