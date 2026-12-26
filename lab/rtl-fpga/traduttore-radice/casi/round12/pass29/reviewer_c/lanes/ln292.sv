module ln292(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0] v;
 always_latch begin if (!clk && (({c,n}) - 0 < 3 && ({c,n}) >= 0)) v[{c,n}] = d; if (a[1]) begin if (!clk && ((c ? {n,c,n} == 0 : {n,c,n} == 2))) v[{n,c,n}] = d; end end
 always_latch begin if (!clk && (!({n,n} < 3 || {n,n} >= 11))) v[{n,n}] = ~d; end
 always_latch begin if (a[9]) begin if (!clk && ((c || n[0]) && (i >= 11 && i < 16))) v[i] = ~d; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
