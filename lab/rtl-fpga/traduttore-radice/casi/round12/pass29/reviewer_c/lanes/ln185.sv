module ln185(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [16];
 always_latch begin if (a[8]) begin if (!clk && (i ^ 3 >= 0 && i ^ 3 < 3)) v[i ^ 3] = ~d; end if (!clk && (!(5'(a) < 0 || 5'(a) >= 3))) v[5'(a)] = ~d; if (a[7]) begin if (!clk && ((c ? i * 2 == 0 : i * 2 == 2))) v[i * 2] = d; end end
 always_latch begin if (!(!clk && ({i,c} > 2 && 15 >= {i,c}))) ; else v[{i,c}] = d; if (!(!clk && (5'(a) >= 3 && 5'(a) < 16))) ; else v[5'(a)] = ~d; if (!(!clk && ({2'b0,i} >= 3 && {2'b0,i} < 16))) ; else v[{2'b0,i}] = d; end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
