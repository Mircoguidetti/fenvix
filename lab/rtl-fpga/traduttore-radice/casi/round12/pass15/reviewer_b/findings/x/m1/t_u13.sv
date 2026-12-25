interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u13(input clk, input [7:0] d, output logic [7:0] y); localparam E = 0; logic [7:0] x; if (E) assign x = d; assign y = E ? x : d; endmodule
