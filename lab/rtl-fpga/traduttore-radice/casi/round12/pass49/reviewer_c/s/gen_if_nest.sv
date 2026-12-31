//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
for (genvar i = 0; i < 8; i++) begin : g if (i[0]) assign y[i] = a[i]; else if (i == 4) assign y[i] = b[i]; else assign y[i] = a[i] ^ b[i]; end assign z = 0;
endmodule
