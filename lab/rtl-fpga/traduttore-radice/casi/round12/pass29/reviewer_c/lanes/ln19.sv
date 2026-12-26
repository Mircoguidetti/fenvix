module ln19(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [16];
 always_comb begin for (int k = 0; k < 9; k++) v[k] = d + k; if (!(i - n <= 8)) ; else v[i - n] = d; if (i + 1 inside {[0:8]}) v[i + 1] = q; end
 always_comb begin for (int k = 9; k < 16; k++) v[k] = d + k; if (a[12]) begin if ({n,c,n} inside {[9:15]}) v[{n,c,n}] = d ^ a[7:0]; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
