
module do_loop (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always_comb begin automatic int i = 0; y = 0; do begin y = y + d[i]; i++; end while (i < 16); end
endmodule
