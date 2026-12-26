module ln110(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [23:0][1:0] v;
 always_latch begin if (!clk && ((ad >> 2 == 0 || ad >> 2 == 13))) v[ad >> 2] = d; end
 always_latch begin if (!(!clk && (({s[7],s}) - 14 < 10 && ({s[7],s}) >= 14))) ; else v[{s[7],s}] = ~d; end
 always_comb begin y = 0; for (int k = 0; k < 24; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 24];
endmodule
