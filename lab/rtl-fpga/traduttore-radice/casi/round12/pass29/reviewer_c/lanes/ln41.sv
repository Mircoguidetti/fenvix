module ln41(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [23:0][3:0] v;
 always_latch begin if (!clk && ((i * 2 == 0 || i * 2 == 5))) v[i * 2] = ~d; if (!clk && ({i,c} >= 0 && {i,c} < 6)) v[{i,c}] = d; end
 always_latch begin if (!(!clk && (ad[9:2] inside {[6:7]}))) ; else v[ad[9:2]] = d; if (!(!clk && ({n,n} >= 6 && {n,n} < 8))) ; else v[{n,n}] = ~d; if (!clk && ((i * 2) - 6 < 2 && (i * 2) >= 6)) v[i * 2] = ~d; end
 always_latch begin if (a[8]) begin if (!clk && (s inside {[8:23]})) v[s] = ~d; end if (!clk && ((c || n[0]) && (c ? i : n >= 8 && c ? i : n < 24))) v[c ? i : n] = d; if (!clk && ((c || n[0]) && (i >= 8 && i < 24))) v[i] = d; end
 always_comb begin y = 0; for (int k = 0; k < 24; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 24];
endmodule
