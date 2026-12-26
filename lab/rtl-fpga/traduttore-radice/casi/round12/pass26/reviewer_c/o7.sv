module o7(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
int i; always_comb begin q = 0; i = 0; while (i < 8) begin if (a[i]) q = q + 1; i++; end r = 0; repeat (3) r = {r[6:0], a[7]} ^ b; s = 0; do begin s = s + i; i--; end while (i > 4); end
endmodule
