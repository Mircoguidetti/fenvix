module ln271(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [7:0] v [24];
 always_latch begin if (!clk && ((c ? {2'b0,i} == 0 : {2'b0,i} == 10))) v[{2'b0,i}] = ~d; if (a[13]) begin if (!clk && (!(s < 0 || s >= 11))) v[s] = d; end if (!(!clk && ((c || n[0]) && (a >= 0 && a < 11)))) ; else v[a] = d; end
 always_latch begin if (a[3]) begin if (!clk && (({n,c,n}) - 11 < 11 && ({n,c,n}) >= 11)) v[{n,c,n}] = ~d; end end
 always_latch begin if (a[3]) begin if (!clk && ((c ? a[7:0] == 22 : a[7:0] == 23))) v[a[7:0]] = d; end end
 always_comb begin y = 0; for (int k = 0; k < 24; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 24];
endmodule
