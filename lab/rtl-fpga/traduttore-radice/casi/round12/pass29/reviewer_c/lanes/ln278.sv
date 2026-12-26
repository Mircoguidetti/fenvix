module ln278(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [31:0][3:0] v;
 always_comb begin for (int k = 0; k < 2; k++) v[k] = d[3:0] >> (k%3); if (!(({i[4],i}) - 0 < 2 && ({i[4],i}) >= 0)) ; else v[{i[4],i}] = q; end
 always_comb begin for (int k = 2; k < 9; k++) v[k] = d[3:0] >> (k%3); if (a[12]) begin if (c ? i : n >= 2 && c ? i : n < 9) v[c ? i : n] = ~d; end end
 always_comb begin for (int k = 9; k < 32; k++) v[k] = d[3:0] >> (k%3); if (!(!(i * 2 < 9 || i * 2 >= 32))) ; else v[i * 2] = q; if (!((a) - 9 < 23 && (a) >= 9)) ; else v[a] = d; end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
