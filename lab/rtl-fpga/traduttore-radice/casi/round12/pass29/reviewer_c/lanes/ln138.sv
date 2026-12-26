module ln138(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [16];
 always_latch begin if (a[10]) begin if (!clk && (!({c,n} < 0 || {c,n} >= 8))) v[{c,n}] = d; end if (a[4]) begin if (!clk && (!(s < 0 || s >= 8))) v[s] = d; end end
 always_latch begin if (a[13]) begin if (!clk && ({n,n} >= 8 && {n,n} < 12)) v[{n,n}] = ~d; end end
 always_latch begin if (!clk && (c ? i : n inside {[12:15]})) v[c ? i : n] = d; if (a[3]) begin if (!clk && ((c || n[0]) && (i >= 12 && i < 16))) v[i] = d; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
