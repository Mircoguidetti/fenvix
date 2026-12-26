module ln131(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [32];
 always_comb begin for (int k = 0; k < 17; k++) v[k] = d + k; if ((ad[9:2] == 0 || ad[9:2] == 16)) v[ad[9:2]] = d; end
 always_comb begin for (int k = 17; k < 25; k++) v[k] = d + k; if (a[1]) begin if ((i * 2) - 17 < 8 && (i * 2) >= 17) v[i * 2] = ~d; end if (a[13]) begin if (!(s + n < 17 || s + n >= 25)) v[s + n] = ~d; end if (a[13]) begin if ((c || n[0]) && (i >= 17 && i < 25)) v[i] = q; end end
 always_comb begin for (int k = 25; k < 32; k++) v[k] = d + k; if (a[3]) begin if ({c,n} inside {[25:31]}) v[{c,n}] = q; end end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
