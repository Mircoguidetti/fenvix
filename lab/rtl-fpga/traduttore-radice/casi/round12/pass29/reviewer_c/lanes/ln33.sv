module ln33(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0][3:0] v;
 always_latch begin if (!(!clk && ((c || n[0]) && (c ? i : n >= 0 && c ? i : n < 14)))) ; else v[c ? i : n] = ~d; end
 always_latch begin if (!clk && ((c ? i * 2 == 14 : i * 2 == 15))) v[i * 2] = ~d; if (!clk && (i + n > 13 && 15 >= i + n)) v[i + n] = d; if (a[11]) begin if (!clk && ({n,n} > 13 && 15 >= {n,n})) v[{n,n}] = d; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
