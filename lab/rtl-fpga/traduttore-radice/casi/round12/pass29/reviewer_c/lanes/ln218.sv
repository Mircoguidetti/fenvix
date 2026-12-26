module ln218(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [31:0][1:0] v;
 always_comb begin for (int k = 0; k < 4; k++) v[k] = d[3:0] >> (k%3); if (!((ad >> 2 == 0 || ad >> 2 == 3))) ; else v[ad >> 2] = d ^ a[7:0]; end
 always_comb begin for (int k = 4; k < 32; k++) v[k] = d[3:0] >> (k%3); if (a[6]) begin if ((c || n[0]) && ($unsigned(s) >= 4 && $unsigned(s) < 32)) v[$unsigned(s)] = d ^ a[7:0]; end end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
