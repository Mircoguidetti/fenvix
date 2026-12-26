module ln243(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [31:0] v;
 always_comb begin for (int k = 0; k < 2; k++) v[k] = d[k%8]; if (!((ad[9:2] == 0 || ad[9:2] == 1))) ; else v[ad[9:2]] = q; end
 always_comb begin for (int k = 2; k < 15; k++) v[k] = d[k%8]; if (!(ad >> 2 < 2 || ad >> 2 >= 15)) v[ad >> 2] = q; end
 always_comb begin for (int k = 15; k < 32; k++) v[k] = d[k%8]; if (a[2]) begin if (!(s + n < 15 || s + n >= 32)) v[s + n] = ~d; end end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
