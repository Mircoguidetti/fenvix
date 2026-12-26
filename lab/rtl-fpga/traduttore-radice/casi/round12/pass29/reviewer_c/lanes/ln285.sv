module ln285(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [32];
 always_comb begin for (int k = 0; k < 15; k++) v[k] = d + k; if (a[4]) begin if ((a == 0 || a == 14)) v[a] = d ^ a[7:0]; end if (!((c ? i + 1 == 0 : i + 1 == 14))) ; else v[i + 1] = d; if (({n,n}) - 0 < 15 && ({n,n}) >= 0) v[{n,n}] = d; end
 always_comb begin for (int k = 15; k < 19; k++) v[k] = d + k; if (!((c ? i * 2 == 15 : i * 2 == 18))) ; else v[i * 2] = ~d; if (!(({i[4],i}) - 15 < 4 && ({i[4],i}) >= 15)) ; else v[{i[4],i}] = d ^ a[7:0]; if (a[11]) begin if (!($unsigned(s) < 15 || $unsigned(s) >= 19)) v[$unsigned(s)] = d ^ a[7:0]; end end
 always_comb begin for (int k = 19; k < 32; k++) v[k] = d + k; if (a[6]) begin if (s >= 19 && s < 32) v[s] = q; end end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
