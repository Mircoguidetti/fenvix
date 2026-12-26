module ln223(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [31:0] v;
 always_latch begin if (a[11]) begin if (!clk && (c ? i : n >= 0 && c ? i : n < 7)) v[c ? i : n] = d; end end
 always_latch begin if (!clk && (!(s < 7 || s >= 15))) v[s] = ~d; if (!(!clk && ((i + 1) - 7 < 8 && (i + 1) >= 7))) ; else v[i + 1] = d; if (!clk && (({s[7],s} == 7 || {s[7],s} == 14))) v[{s[7],s}] = ~d; end
 always_latch begin if (a[6]) begin if (!clk && (s + n >= 15 && s + n < 32)) v[s + n] = d; end if (!clk && (!({c,n} < 15 || {c,n} >= 32))) v[{c,n}] = ~d; if (!(!clk && ((ad >> 2 == 15 || ad >> 2 == 31)))) ; else v[ad >> 2] = ~d; end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
