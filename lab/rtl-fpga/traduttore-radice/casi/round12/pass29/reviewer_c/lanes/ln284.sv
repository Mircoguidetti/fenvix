module ln284(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0][1:0] v;
 always_latch begin if (!clk && (!(a[7:0] < 0 || a[7:0] >= 2))) v[a[7:0]] = ~d; end
 always_latch begin if (!(!clk && ((c ? i : n == 2 || c ? i : n == 5)))) ; else v[c ? i : n] = d; end
 always_latch begin if (!(!clk && (i inside {[6:15]}))) ; else v[i] = d; if (a[10]) begin if (!clk && ((i == 6 || i == 15))) v[i] = d; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
