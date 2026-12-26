module ln139(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [16];
 always_comb begin for (int k = 0; k < 9; k++) v[k] = d + k; if (a[7]) begin if (!({s[7],s} < 0 || {s[7],s} >= 9)) v[{s[7],s}] = q; end if (a[10]) begin if ((c || n[0]) && (c ? i : n >= 0 && c ? i : n < 9)) v[c ? i : n] = ~d; end end
 always_comb begin for (int k = 9; k < 12; k++) v[k] = d + k; if (a[3]) begin if (({i[4],i} == 9 || {i[4],i} == 11)) v[{i[4],i}] = d; end end
 always_comb begin for (int k = 12; k < 16; k++) v[k] = d + k; if ((c || n[0]) && ({i[4],i} >= 12 && {i[4],i} < 16)) v[{i[4],i}] = q; end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
