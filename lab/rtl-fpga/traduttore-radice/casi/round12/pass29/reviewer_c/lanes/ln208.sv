module ln208(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [31:0][1:0] v;
 always_latch begin if (!(!clk && (!(a - 4 < 0 || a - 4 >= 2)))) ; else v[a - 4] = ~d; if (a[1]) begin if (!clk && (!({n,n} < 0 || {n,n} >= 2))) v[{n,n}] = d; end if (!clk && ((c || n[0]) && (c ? i : n >= 0 && c ? i : n < 2))) v[c ? i : n] = ~d; end
 always_latch begin if (a[6]) begin if (!clk && (c ? i : n >= 2 && c ? i : n < 32)) v[c ? i : n] = d; end end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
