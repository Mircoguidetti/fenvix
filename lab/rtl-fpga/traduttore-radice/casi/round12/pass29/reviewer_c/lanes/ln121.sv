module ln121(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0] v;
 always_latch begin if (!clk && (!(a - 6 < 0 || a - 6 >= 10))) v[a - 6] = d; end
 always_latch begin if (!clk && ((ad[9:2] == 10 || ad[9:2] == 15))) v[ad[9:2]] = ~d; if (!clk && (!(s + n < 10 || s + n >= 16))) v[s + n] = d; if (!(!clk && ((c ? ad[9:2] == 10 : ad[9:2] == 15)))) ; else v[ad[9:2]] = d; end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
