module ln200(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0] v;
 always_latch begin if (!(!clk && ((c || n[0]) && (i & 5'h1e >= 0 && i & 5'h1e < 12)))) ; else v[i & 5'h1e] = d; if (a[9]) begin if (!clk && (s + n >= 0 && s + n < 12)) v[s + n] = d; end end
 always_latch begin if (a[3]) begin if (!clk && ((i ^ 3) - 12 < 4 && (i ^ 3) >= 12)) v[i ^ 3] = ~d; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
