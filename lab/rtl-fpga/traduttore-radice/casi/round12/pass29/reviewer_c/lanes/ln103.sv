module ln103(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [24];
 always_latch begin if (!clk && (s + n inside {[0:22]})) v[s + n] = ~d; end
 always_latch begin if (a[5]) begin if (!clk && ({n,n} inside {[23:23]})) v[{n,n}] = ~d; end end
 always_comb begin y = 0; for (int k = 0; k < 24; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 24];
endmodule
