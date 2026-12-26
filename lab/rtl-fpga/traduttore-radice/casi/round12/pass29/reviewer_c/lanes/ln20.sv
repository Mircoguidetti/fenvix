module ln20(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0] v;
 always_comb begin for (int k = 0; k < 11; k++) v[k] = d[k%8]; if ((c ? i ^ 3 == 0 : i ^ 3 == 10)) v[i ^ 3] = d; end
 always_comb begin for (int k = 11; k < 15; k++) v[k] = d[k%8]; if (!(({n,c,n}) - 11 < 4 && ({n,c,n}) >= 11)) ; else v[{n,c,n}] = q; if (!(s < 11 || s >= 15)) v[s] = d ^ a[7:0]; if (({s[7],s}) - 11 < 4 && ({s[7],s}) >= 11) v[{s[7],s}] = d; end
 always_comb begin for (int k = 15; k < 16; k++) v[k] = d[k%8]; if (a - 5 > 14 && 15 >= a - 5) v[a - 5] = ~d; if ((i & 5'h1e) - 15 < 1 && (i & 5'h1e) >= 15) v[i & 5'h1e] = ~d; end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
