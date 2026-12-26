module ln160(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0][1:0] v;
 always_latch begin if (!clk && ((c ? i * 2 == 0 : i * 2 == 2))) v[i * 2] = d; if (a[13]) begin if (!clk && ((a) - 0 < 3 && (a) >= 0)) v[a] = ~d; end if (!clk && (s + n inside {[0:2]})) v[s + n] = ~d; end
 always_latch begin if (!(!clk && (i * 2 inside {[3:6]}))) ; else v[i * 2] = d; end
 always_latch begin if (a[0]) begin if (!clk && ({s[7],s} > 6 && 15 >= {s[7],s})) v[{s[7],s}] = d; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
