module ln167(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0] v;
 always_latch begin if (!clk && ((c || n[0]) && (i - n >= 0 && i - n < 6))) v[i - n] = d; end
 always_latch begin if (!(!clk && ((c ? ad >> 2 == 6 : ad >> 2 == 15)))) ; else v[ad >> 2] = d; if (!clk && (ad >> 2 > 5 && 15 >= ad >> 2)) v[ad >> 2] = d; if (a[14]) begin if (!clk && ((a[7:0] == 6 || a[7:0] == 15))) v[a[7:0]] = d; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
