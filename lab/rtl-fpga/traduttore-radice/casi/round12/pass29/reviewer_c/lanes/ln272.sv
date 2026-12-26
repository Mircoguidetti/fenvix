module ln272(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [23:0][1:0] v;
 always_comb begin for (int k = 0; k < 3; k++) v[k] = d[3:0] >> (k%3); if ((ad >> 2 == 0 || ad >> 2 == 2)) v[ad >> 2] = ~d; if (a[7]) begin if (({n,c,n} == 0 || {n,c,n} == 2)) v[{n,c,n}] = ~d; end end
 always_comb begin for (int k = 3; k < 21; k++) v[k] = d[3:0] >> (k%3); if (!(5'(a) inside {[3:20]})) ; else v[5'(a)] = d ^ a[7:0]; end
 always_comb begin for (int k = 21; k < 24; k++) v[k] = d[3:0] >> (k%3); if (a[10]) begin if ((c ? c ? i : n == 21 : c ? i : n == 23)) v[c ? i : n] = ~d; end end
 always_comb begin y = 0; for (int k = 0; k < 24; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 24];
endmodule
