//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
always_comb begin unique if (s == 0) y = a; else if (s == 1) y = b; else y = 0; z = 0; end
endmodule
