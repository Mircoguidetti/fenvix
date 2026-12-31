//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
always_ff @(posedge clk) begin y <= a; a1: assert (a != 3) else $error("x %0d", a); end assign z = 0; cover property (@(posedge clk) e ##1 w);
endmodule
