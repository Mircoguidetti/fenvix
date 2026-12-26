module k5(input clk, en, f, input [7:0] a, output logic [7:0] q, r);
interface_x x(clk, en); assign x.d = a; always @(posedge x.c iff x.e) q <= x.d; assign r = q;
endmodule
interface interface_x(input c, input e); logic [7:0] d; endinterface
module k5t(input clk, en, f, input [7:0] a, output logic [7:0] q, r); k5 u(.*); endmodule
