module ln276(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [31:0][1:0] v;
 always_comb begin for (int k = 0; k < 7; k++) v[k] = d[3:0] >> (k%3); if (!({i,c} < 0 || {i,c} >= 7)) v[{i,c}] = d ^ a[7:0]; if (a[5]) begin if ((c ? {2'b0,i} == 0 : {2'b0,i} == 6)) v[{2'b0,i}] = d; end end
 always_comb begin for (int k = 7; k < 32; k++) v[k] = d[3:0] >> (k%3); if (!(c ? i : n >= 7 && c ? i : n < 32)) ; else v[c ? i : n] = d; end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
