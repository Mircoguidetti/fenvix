
module cnt_while (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always_comb begin automatic int i = 0; y = 0; while (i < 16 && !d[i]) begin y = y + 1; i++; end end
endmodule
