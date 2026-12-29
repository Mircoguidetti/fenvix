module q64 #(parameter N=64)(input logic clk, input logic signed [N-1:0][31:0] acc, input logic [15:0] scale, input logic [4:0] shift, input logic signed [8:0] zp, output logic [N-1:0][7:0] q);
  for (genvar i=0;i<N;i++) begin logic signed [48:0] p, r; logic signed [31:0] t; always_ff @(posedge clk) p <= $signed(acc[i]) * $signed({1'b0,scale}); always_comb begin r = (p + (49'sd1 <<< shift)) >>> (shift + 1); t = 32'(r) + 32'(zp); end always_ff @(posedge clk) q[i] <= t > 127 ? 8'h7f : t < -128 ? 8'h80 : t[7:0]; end
endmodule
