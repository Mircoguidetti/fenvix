module t #(L=16, W=32)(input logic clk, input logic [3:0] rot, input logic [L*W-1:0] d, input logic [L-1:0] mask, input logic [1:0] op, input logic v, output logic [L*W-1:0] q, output logic [L-1:0] m, output logic [W+3:0] sum, output logic ov);
  logic [L*W-1:0] s1; logic [L-1:0] m1; logic v1; logic [1:0] o1;
  always_ff @(posedge clk) begin v1 <= v; ov <= v1; if (v) begin o1 <= op; for (int i = 0; i < L; i++) begin s1[((i + int'(rot)) % L) * W +: W] <= d[i*W +: W]; m1[4'(i) + rot] <= mask[i]; end end end
  always_ff @(posedge clk) if (v1) begin automatic logic [W+3:0] t = 0; for (int i = 0; i < L; i++) begin if (!m1[i]) begin q[i*W +: W] <= '0; continue; end t += s1[i*W +: W]; unique case (o1) 0: q[i*W +: W] <= s1[i*W +: W]; 1: q[i*W +: W] <= {s1[i*W + 16 +: 16], s1[i*W +: 16]} ^ 32'h80000000; 2: q[i*W +: W] <= $signed(s1[i*W +: W]) >>> 3; 3: q[i*W +: W] <= s1[i*W + W - 1] ? '0 : s1[i*W +: W]; endcase end sum <= t; m <= m1; end
endmodule
