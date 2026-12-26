module ln211(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [32];
 always_latch begin if (a[4]) begin if (!clk && ((i & 5'h1e == 0 || i & 5'h1e == 0))) v[i & 5'h1e] = ~d; end if (a[5]) begin if (!clk && ((c ? i ^ 3 == 0 : i ^ 3 == 0))) v[i ^ 3] = ~d; end end
 always_latch begin if (!clk && ((c ? 5'(a) == 1 : 5'(a) == 31))) v[5'(a)] = ~d; if (!clk && ((c ? c ? i : n == 1 : c ? i : n == 31))) v[c ? i : n] = d; if (a[13]) begin if (!clk && ((ad >> 2) - 1 < 31 && (ad >> 2) >= 1)) v[ad >> 2] = d; end end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
