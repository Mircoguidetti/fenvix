module ln250(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [23:0] v;
 always_latch begin if (a[14]) begin if (!clk && ((c ? {2'b0,i} == 0 : {2'b0,i} == 5))) v[{2'b0,i}] = ~d; end end
 always_latch begin if (!(!clk && (!(c ? i : n < 6 || c ? i : n >= 18)))) ; else v[c ? i : n] = d; if (a[12]) begin if (!clk && ((c ? {s[7],s} == 6 : {s[7],s} == 17))) v[{s[7],s}] = d; end end
 always_latch begin if (!clk && ((c || n[0]) && (i + n >= 18 && i + n < 24))) v[i + n] = ~d; end
 always_comb begin y = 0; for (int k = 0; k < 24; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 24];
endmodule
