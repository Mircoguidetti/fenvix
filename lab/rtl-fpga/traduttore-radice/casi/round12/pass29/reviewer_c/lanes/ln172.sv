module ln172(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [32];
 always_comb begin for (int k = 0; k < 7; k++) v[k] = d + k; if (a[6]) begin if (!(s + n < 0 || s + n >= 7)) v[s + n] = d ^ a[7:0]; end end
 always_comb begin for (int k = 7; k < 32; k++) v[k] = d + k; if (a[0]) begin if (a - 8 inside {[7:31]}) v[a - 8] = d ^ a[7:0]; end end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
