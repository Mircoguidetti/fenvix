//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
always_comb for (int i = 0; i < 4; i++) begin y[2*i] = a[i]; y[2*i+1] = b[i]; end assign z = 0;
endmodule
