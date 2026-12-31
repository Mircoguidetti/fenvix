// fft butterfly, 32 points, twiddle table, saturating
module bf #(W=16)(input logic clk, input logic signed [W-1:0] ar, ai, br, bi, wr, wi, output logic signed [W-1:0] xr, xi, yr, yi);
  logic signed [2*W:0] pr, pi; logic signed [W+1:0] a, b, c, d;
  function automatic logic signed [W-1:0] sat(input logic signed [W+1:0] v); if (v > $signed({3'b0, {W-1{1'b1}}})) return {1'b0, {W-1{1'b1}}}; else if (v < $signed({3'b111, {W-1{1'b0}}})) return {1'b1, {W-1{1'b0}}}; else return v[W-1:0]; endfunction
  always_comb begin pr = br * wr - bi * wi; pi = br * wi + bi * wr; a = ar + (W+2)'(pr >>> (W-1)); b = ai + (W+2)'(pi >>> (W-1)); c = ar - (W+2)'(pr >>> (W-1)); d = ai - (W+2)'(pi >>> (W-1)); end
  always_ff @(posedge clk) begin xr <= sat(a); xi <= sat(b); yr <= sat(c); yi <= sat(d); end
endmodule
module t #(LN=5, N=1<<LN, W=16)(input logic clk, input logic signed [N-1:0][W-1:0] ir, ii, output logic signed [N-1:0][W-1:0] o_r, o_i);
  localparam logic signed [W-1:0] CO [16] = '{32767, 32137, 30273, 27245, 23170, 18204, 12539, 6393, 0, -6393, -12539, -18204, -23170, -27245, -30273, -32137};
  localparam logic signed [W-1:0] SI [16] = '{0, -6393, -12539, -18204, -23170, -27245, -30273, -32137, -32767, -32137, -30273, -27245, -23170, -18204, -12539, -6393};
  logic signed [N-1:0][W-1:0] r [LN+1], i [LN+1]; assign r[0] = ir, i[0] = ii, o_r = r[LN], o_i = i[LN];
  for (genvar s = 0; s < LN; s++) for (genvar k = 0; k < N/2; k++) begin localparam H = 1 << s; localparam G = k / H, P = k % H, A = G*2*H + P, B = A + H; bf #(W) u(.clk, .ar(r[s][A]), .ai(i[s][A]), .br(r[s][B]), .bi(i[s][B]), .wr(CO[P * (16 / H)]), .wi(SI[P * (16 / H)]), .xr(r[s+1][A]), .xi(i[s+1][A]), .yr(r[s+1][B]), .yi(i[s+1][B])); end
endmodule
