module ln21(input clk, input rst, input [15:0] a, input [31:0] ad, input signed [7:0] s, input [4:0] i, input [2:0] n, input c, input [7:0] d, output logic [31:0] y, output logic [7:0] q);
 logic [15:0][3:0] v;
 always @(posedge clk) begin if (a[7]) begin if (s >= 0 && s < 7) v[s] <= ~d; end if (!((ad >> 2) - 0 < 7 && (ad >> 2) >= 0)) ; else v[ad >> 2] <= d; if (!((c ? i ^ 3 == 0 : i ^ 3 == 6))) ; else v[i ^ 3] <= d ^ a[7:0]; end
 always @(posedge clk) begin if (({i[4],i} == 7 || {i[4],i} == 11)) v[{i[4],i}] <= d ^ a[7:0]; for (int k = 7; k < 12; k++) if (rst) v[k] <= 0; if (!(a[7:0] inside {[7:11]})) ; else v[a[7:0]] <= d; end
 always @(posedge clk) begin if (a[15]) begin if ({n,c,n} inside {[12:15]}) v[{n,c,n}] <= d; end end
 always_comb begin y = 0; for (int k = 0; k < 16; k++) y = {y[28:0], y[31:29]} ^ 32'(v[k]); end
 always @(posedge clk) q <= v[a % 16];
endmodule
