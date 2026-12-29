
module x25(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
always_comb begin : bl int n; n = 0; while (n < 8 && !a[n]) n++; q = n; r = 0; do begin r += n; n--; end while (n > 0); end
endmodule
