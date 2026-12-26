module ln248(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [23:0] v;
 always_comb begin for (int k = 0; k < 7; k++) v[k] = d[k%8]; if (a[13]) begin if ((5'(a) == 0 || 5'(a) == 6)) v[5'(a)] = d; end if (a[15]) begin if (ad[9:2] <= 6) v[ad[9:2]] = d ^ a[7:0]; end end
 always_comb begin for (int k = 7; k < 23; k++) v[k] = d[k%8]; if (a[8]) begin if (!(s + n < 7 || s + n >= 23)) v[s + n] = ~d; end if (!(s + n >= 7 && s + n < 23)) ; else v[s + n] = d ^ a[7:0]; end
 always_comb begin for (int k = 23; k < 24; k++) v[k] = d[k%8]; if (a[9]) begin if ({n,c,n} >= 23 && {n,c,n} < 24) v[{n,c,n}] = d; end end
 always_comb begin y = 0; for (int k = 0; k < 24; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 24];
endmodule
