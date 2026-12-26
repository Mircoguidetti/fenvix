module ln125(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0][1:0] v;
 always_latch begin if (!(!clk && (a[7:0] <= 13))) ; else v[a[7:0]] = d; end
 always_latch begin if (a[14]) begin if (!clk && ((c ? a == 14 : a == 15))) v[a] = ~d; end if (!(!clk && (i + 1 > 13 && 15 >= i + 1))) ; else v[i + 1] = ~d; if (!clk && (a > 13 && 15 >= a)) v[a] = d; end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
