module ln45(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [32];
 always_comb begin for (int k = 0; k < 9; k++) v[k] = d + k; if (5'(a) >= 0 && 5'(a) < 9) v[5'(a)] = d; end
 always_comb begin for (int k = 9; k < 16; k++) v[k] = d + k; if (a[6]) begin if (a[7:0] > 8 && 15 >= a[7:0]) v[a[7:0]] = ~d; end end
 always_comb begin for (int k = 16; k < 32; k++) v[k] = d + k; if (!(i & 5'h1e >= 16 && i & 5'h1e < 32)) ; else v[i & 5'h1e] = d; if (({2'b0,i} == 16 || {2'b0,i} == 31)) v[{2'b0,i}] = d; if (a[8]) begin if ((i + n == 16 || i + n == 31)) v[i + n] = d ^ a[7:0]; end end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
