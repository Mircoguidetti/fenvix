module ln90(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0][1:0] v;
 always_comb begin for (int k = 0; k < 8; k++) v[k] = d[3:0] >> (k%3); if ((c || n[0]) && (i + 1 >= 0 && i + 1 < 8)) v[i + 1] = q; if ((c ? a == 0 : a == 7)) v[a] = q; if (!({i[4],i} < 0 || {i[4],i} >= 8)) v[{i[4],i}] = d; end
 always_comb begin for (int k = 8; k < 16; k++) v[k] = d[3:0] >> (k%3); if (ad[9:2] inside {[8:15]}) v[ad[9:2]] = d ^ a[7:0]; if (a[0]) begin if (s >= 8 && s < 16) v[s] = ~d; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
