interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u7(input clk, input [7:0] d, input e, output logic [7:0] y); logic [7:0] w; always_latch if (e) w = d; assign y = w; endmodule
