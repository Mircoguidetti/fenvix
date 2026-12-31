//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
`define MAX(p,q) ((p) > (q) ? (p) : (q))
 assign y = `MAX(a, b); assign z = 0;
endmodule
