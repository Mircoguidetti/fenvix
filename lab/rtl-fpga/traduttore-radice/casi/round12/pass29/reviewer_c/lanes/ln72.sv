module ln72(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0][1:0] v;
 always_comb begin for (int k = 0; k < 6; k++) v[k] = d[3:0] >> (k%3); if (a[0]) begin if ((c ? {n,n} == 0 : {n,n} == 5)) v[{n,n}] = ~d; end end
 always_comb begin for (int k = 6; k < 16; k++) v[k] = d[3:0] >> (k%3); if (a[2]) begin if (s + n >= 6 && s + n < 16) v[s + n] = q; end if (!(i * 2 >= 6 && i * 2 < 16)) ; else v[i * 2] = d ^ a[7:0]; if (a[15]) begin if (({2'b0,i}) - 6 < 10 && ({2'b0,i}) >= 6) v[{2'b0,i}] = q; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
