module ln288(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [31:0] v;
 always_latch begin if (!clk && ((i & 5'h1e == 0 || i & 5'h1e == 23))) v[i & 5'h1e] = ~d; if (a[15]) begin if (!clk && ((i - n == 0 || i - n == 23))) v[i - n] = ~d; end if (!clk && (!(s + n < 0 || s + n >= 24))) v[s + n] = d; end
 always_latch begin if (a[4]) begin if (!clk && (ad[9:2] > 23 && 25 >= ad[9:2])) v[ad[9:2]] = d; end end
 always_latch begin if (a[14]) begin if (!clk && (a inside {[26:31]})) v[a] = ~d; end end
 always_comb begin y = 0; for (int k = 0; k < 32; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 32];
endmodule
