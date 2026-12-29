module quant #(parameter N=8)(input logic clk, input logic signed [31:0] acc [N], input logic [15:0] scale, input logic [4:0] shift, input logic signed [8:0] zp, input logic relu, output logic [N*8-1:0] q);
  for (genvar i=0;i<N;i++) begin logic signed [48:0] p, r; logic signed [31:0] t;
   always_comb begin p = acc[i] * $signed({1'b0,scale}); r = (shift==0) ? p : (p + (49'sd1 <<< (shift-1))) >>> shift; t = 32'(r) + 32'(zp); end
   always_ff @(posedge clk) if (t > 127) q[8*i+:8] <= 8'h7f; else if (t < (relu ? 32'(zp) : -32'sd128)) q[8*i+:8] <= relu ? zp[7:0] : 8'h80; else q[8*i+:8] <= t[7:0]; end
endmodule
