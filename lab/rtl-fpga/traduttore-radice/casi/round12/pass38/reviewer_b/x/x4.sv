
module x4(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
always_comb begin q = '0; for (int k = 0; k < 8; k++) q[k] = a[7-k]; r = {<<8{v}}; end
endmodule
