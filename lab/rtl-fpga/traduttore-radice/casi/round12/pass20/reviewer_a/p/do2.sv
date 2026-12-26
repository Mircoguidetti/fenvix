
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb begin int i; i = 0; o = 0; do begin o = o + a[i]; i++; end while (i < 8); end assign e = $countones(a);
endmodule
