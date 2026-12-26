module ln3(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0][3:0] v;
 always_latch begin if (a[15]) begin if (!clk && (5'(a) <= 5)) v[5'(a)] = d; end end
 always_latch begin if (!clk && (c ? i : n inside {[6:15]})) v[c ? i : n] = d; if (!clk && ((c ? 5'(a) == 6 : 5'(a) == 15))) v[5'(a)] = ~d; if (a[12]) begin if (!clk && (!($unsigned(s) < 6 || $unsigned(s) >= 16))) v[$unsigned(s)] = d; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
