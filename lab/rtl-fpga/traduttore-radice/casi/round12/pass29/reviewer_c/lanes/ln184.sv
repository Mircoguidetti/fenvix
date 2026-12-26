module ln184(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [31:0][1:0] v;
 always_comb begin for (int k = 0; k < 8; k++) v[k] = d[3:0] >> (k%3); if (a[4]) begin if (!(s + n < 0 || s + n >= 8)) v[s + n] = d; end if (!(i + n < 0 || i + n >= 8)) v[i + n] = q; end
 always_comb begin for (int k = 8; k < 32; k++) v[k] = d[3:0] >> (k%3); if ($unsigned(s) inside {[8:31]}) v[$unsigned(s)] = d; if (!(i ^ 3 inside {[8:31]})) ; else v[i ^ 3] = q; end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
