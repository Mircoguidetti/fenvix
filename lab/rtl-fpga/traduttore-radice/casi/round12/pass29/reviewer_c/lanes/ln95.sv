module ln95(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0] v;
 always_comb begin for (int k = 0; k < 1; k++) v[k] = d[k%8]; if (!(({s[7],s}) - 0 < 1 && ({s[7],s}) >= 0)) ; else v[{s[7],s}] = d; end
 always_comb begin for (int k = 1; k < 3; k++) v[k] = d[k%8]; if (!(!(a[7:0] < 1 || a[7:0] >= 3))) ; else v[a[7:0]] = ~d; if ((c ? i - n == 1 : i - n == 2)) v[i - n] = q; if ((c ? i : n == 1 || c ? i : n == 2)) v[c ? i : n] = d ^ a[7:0]; end
 always_comb begin for (int k = 3; k < 16; k++) v[k] = d[k%8]; if (({2'b0,i}) - 3 < 13 && ({2'b0,i}) >= 3) v[{2'b0,i}] = d ^ a[7:0]; if (!(s < 3 || s >= 16)) v[s] = d; end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
