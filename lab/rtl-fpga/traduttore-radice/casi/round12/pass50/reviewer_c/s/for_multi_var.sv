
module for_multi_var (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always_comb begin y = 0; for (int i = 0, j = 15; i < j; i++, j--) begin y[i] = d[j]; y[j] = d[i]; end end
endmodule
