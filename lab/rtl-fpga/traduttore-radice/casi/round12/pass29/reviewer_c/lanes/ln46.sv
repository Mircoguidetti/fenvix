module ln46(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0] v;
 always_latch begin if (!clk && (i inside {[0:0]})) v[i] = d; end
 always_latch begin if (!clk && (i & 5'h1e inside {[1:9]})) v[i & 5'h1e] = ~d; if (!clk && (s + n >= 1 && s + n < 10)) v[s + n] = d; end
 always_latch begin if (!(!clk && ((ad[9:2] == 10 || ad[9:2] == 15)))) ; else v[ad[9:2]] = ~d; if (a[3]) begin if (!clk && ({i,c} > 9 && 15 >= {i,c})) v[{i,c}] = d; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
