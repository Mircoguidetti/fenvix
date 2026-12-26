module ln249(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [31:0][3:0] v;
 always_latch begin if (a[3]) begin if (!clk && ((c ? i ^ 3 == 0 : i ^ 3 == 19))) v[i ^ 3] = ~d; end end
 always_latch begin if (!clk && ((c || n[0]) && (a[7:0] >= 20 && a[7:0] < 28))) v[a[7:0]] = ~d; if (!(!clk && (i - n >= 20 && i - n < 28))) ; else v[i - n] = d; if (a[10]) begin if (!clk && ((c || n[0]) && (i ^ 3 >= 20 && i ^ 3 < 28))) v[i ^ 3] = ~d; end end
 always_latch begin if (!(!clk && ({2'b0,i} >= 28 && {2'b0,i} < 32))) ; else v[{2'b0,i}] = d; if (a[6]) begin if (!clk && ((a - 5) - 28 < 4 && (a - 5) >= 28)) v[a - 5] = ~d; end end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
