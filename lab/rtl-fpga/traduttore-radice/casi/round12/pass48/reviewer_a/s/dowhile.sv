
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
always_comb begin automatic int k = 0; y = 0; do begin y ^= a >> k; k += 5; end while (k < 32); end
endmodule
