module ln98(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [31:0][3:0] v;
 always_comb begin for (int k = 0; k < 12; k++) v[k] = d[3:0] >> (k%3); if ((c ? {n,c,n} == 0 : {n,c,n} == 11)) v[{n,c,n}] = d; end
 always_comb begin for (int k = 12; k < 32; k++) v[k] = d[3:0] >> (k%3); if ((a - 7 == 12 || a - 7 == 31)) v[a - 7] = d; end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
