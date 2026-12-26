module ln247(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [23:0] v;
 always_latch begin if (!clk && ((c ? i - n == 0 : i - n == 0))) v[i - n] = ~d; if (a[9]) begin if (!clk && (i ^ 3 >= 0 && i ^ 3 < 1)) v[i ^ 3] = d; end end
 always_latch begin if (a[14]) begin if (!clk && (s + n >= 1 && s + n < 12)) v[s + n] = ~d; end if (!(!clk && (a >= 1 && a < 12))) ; else v[a] = ~d; end
 always_latch begin if (!(!clk && (i + n >= 12 && i + n < 24))) ; else v[i + n] = ~d; if (a[6]) begin if (!clk && (i - n > 11 && 23 >= i - n)) v[i - n] = ~d; end if (!(!clk && (5'(a) >= 12 && 5'(a) < 24))) ; else v[5'(a)] = d; end
 always_comb begin y = 0; for (int k = 0; k < 24; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 24];
endmodule
