module ln181(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0] v;
 always_comb begin for (int k = 0; k < 6; k++) v[k] = d[k%8]; if (s + n inside {[0:5]}) v[s + n] = ~d; if (!(a <= 5)) ; else v[a] = q; end
 always_comb begin for (int k = 6; k < 16; k++) v[k] = d[k%8]; if (!({i,c} > 5 && 15 >= {i,c})) ; else v[{i,c}] = ~d; if (a[6]) begin if ((c ? ad[9:2] == 6 : ad[9:2] == 15)) v[ad[9:2]] = ~d; end if (a[1]) begin if (!(s + n < 6 || s + n >= 16)) v[s + n] = ~d; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
