interface ib; logic [7:0] a, b; logic unused; modport x(input a, output b); endinterface
module mm(ib.x p); assign p.b = p.a + 1; endmodule
module t_u14(input clk, input [7:0] d, output logic [7:0] y); wire [7:0] w = d; logic [7:0] v = 8'h55; const logic [7:0] z = 8'h11; assign y = w ^ v ^ z; endmodule
