module ln130(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [23:0] v;
 always_comb begin for (int k = 0; k < 15; k++) v[k] = d[k%8]; if (!(({n,n} == 0 || {n,n} == 14))) ; else v[{n,n}] = d; end
 always_comb begin for (int k = 15; k < 22; k++) v[k] = d[k%8]; if (!(a[7:0] >= 15 && a[7:0] < 22)) ; else v[a[7:0]] = d ^ a[7:0]; end
 always_comb begin for (int k = 22; k < 24; k++) v[k] = d[k%8]; if (a[4]) begin if (!(s < 22 || s >= 24)) v[s] = d; end if (i - n > 21 && 23 >= i - n) v[i - n] = d; if (!(s + n inside {[22:23]})) ; else v[s + n] = d; end
 always_comb begin y = 0; for (int k = 0; k < 24; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 24];
endmodule
