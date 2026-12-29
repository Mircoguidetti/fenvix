module t #(parameter N = 8, W = 12)(input clk, rst, ce, input signed [W-1:0] x, input cw, input [2:0] ca, input signed [7:0] cd, output logic signed [W+10:0] y, output logic signed [W-1:0] r, output logic of);
  logic signed [7:0] c [N]; logic signed [W-1:0] z [N]; logic signed [W+7:0] p [N]; logic signed [W+10:0] s [N/2], s2 [2];
  always_ff @(posedge clk) begin if (cw) c[ca] <= cd;
    if (rst) begin z <= '{default: 0}; p <= '{default: '0}; end else if (ce) begin z[0] <= x; for (int i = 1; i < N; i++) z[i] <= z[i-1]; foreach (p[i]) p[i] <= z[i] * c[i]; end
    if (ce) begin for (int i = 0; i < N/2; i++) s[i] <= p[2*i] + p[2*i+1]; s2[0] <= s[0] + s[1]; s2[1] <= s[2] + s[3]; y <= s2[0] + s2[1]; end end
  wire signed [W+10:0] rn = (y + (1 <<< 6)) >>> 7;
  assign of = rn != $signed(rn[W-1:0]); assign r = !of ? rn[W-1:0] : rn < 0 ? {1'b1, {W-1{1'b0}}} : {1'b0, {W-1{1'b1}}};
endmodule
