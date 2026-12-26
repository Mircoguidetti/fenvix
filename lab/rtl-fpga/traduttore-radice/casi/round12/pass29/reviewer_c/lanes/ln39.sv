module ln39(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [16];
 always @(posedge clk) begin if (!((c ? i : n == 0 || c ? i : n == 0))) ; else v[c ? i : n] = ~d; end
 always @(posedge clk) begin if (!(i inside {[1:6]})) ; else v[i] = d ^ a[7:0]; end
 always @(posedge clk) begin if (!(ad >> 2 > 6 && 15 >= ad >> 2)) ; else v[ad >> 2] = q; end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(negedge clk) q <= v[a % 16];
endmodule
