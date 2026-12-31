module t #(W=8, N=5)(input logic clk, rst, v, input logic signed [W-1:0] x, input logic signed [W-1:0] c [N], output logic signed [2*W+2:0] y, output logic signed [W-1:0] r, output logic ovf);
 // transposed fir with symmetric rounding and clamp
 logic signed [2*W+2:0] s [N]; always_ff @(posedge clk) if (rst) s <= '{default: '0}; else if (v) begin s[N-1] <= x * c[N-1]; for (int i = 0; i < N-1; i++) s[i] <= s[i+1] + x * c[i]; end assign y = s[0];
 logic signed [2*W+2:0] q; always_comb begin q = (y + (y < 0 ? 63 : 64)) >>> 7; ovf = q != (2*W+3)'(signed'(q[W-1:0])); r = ovf ? (q < 0 ? {1'b1, {W-1{1'b0}}} : {1'b0, {W-1{1'b1}}}) : q[W-1:0]; end
endmodule
