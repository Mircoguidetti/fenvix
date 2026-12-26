module ln152(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [23:0] v;
 always_latch begin if (a[15]) begin if (!clk && ($unsigned(s) inside {[0:12]})) v[$unsigned(s)] = ~d; end end
 always_latch begin if (a[9]) begin if (!clk && ({n,n} inside {[13:23]})) v[{n,n}] = d; end if (!(!clk && (s >= 13 && s < 24))) ; else v[s] = d; if (!clk && (s + n inside {[13:23]})) v[s + n] = d; end
 always_comb begin y = 0; for (int k = 0; k < 24; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 24];
endmodule
