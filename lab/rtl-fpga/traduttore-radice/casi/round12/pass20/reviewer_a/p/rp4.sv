
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb begin int i; i = 0; o = 0; do begin i++; if (a[i-1]) continue; o = o + i; end while (i < 8); end logic [31:0] z; always_comb begin z = 0; for (int i = 0; i < 8; i++) if (!a[i]) z += i + 1; end assign e = z;
endmodule
