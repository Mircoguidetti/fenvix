interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u18(input clk, input [7:0] d, output logic [7:0] y); supply1 s; wire x; supply0 [3:0] g; assign y = {s, g, d[2:0]} ; endmodule
