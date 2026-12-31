
module neg_step (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always_comb begin y = 0; for (int i = 15; i >= 0; i -= 3) y[i] = d[15 - i]; end
endmodule
