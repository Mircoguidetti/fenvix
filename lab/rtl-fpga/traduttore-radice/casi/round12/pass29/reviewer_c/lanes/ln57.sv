module ln57(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [16];
 always_latch begin if (a[8]) begin if (!clk && ((c ? {i,c} == 0 : {i,c} == 9))) v[{i,c}] = ~d; end if (a[5]) begin if (!clk && ((c ? a - 8 == 0 : a - 8 == 9))) v[a - 8] = d; end end
 always_latch begin if (!(!clk && (!({i[4],i} < 10 || {i[4],i} >= 15)))) ; else v[{i[4],i}] = d; end
 always_latch begin if (!clk && ((c ? i + 1 == 15 : i + 1 == 15))) v[i + 1] = ~d; end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
