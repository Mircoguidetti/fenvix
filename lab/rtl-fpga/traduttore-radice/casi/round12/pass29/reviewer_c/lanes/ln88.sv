module ln88(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [23:0] v;
 always_latch begin if (a[3]) begin if (!clk && ((c || n[0]) && (c ? i : n >= 0 && c ? i : n < 11))) v[c ? i : n] = d; end end
 always_latch begin if (!clk && ((i ^ 3 == 11 || i ^ 3 == 23))) v[i ^ 3] = d; end
 always_comb begin y = 0; for (int k = 0; k < 24; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 24];
endmodule
