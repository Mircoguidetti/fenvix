module n7 #(parameter N=4, W=8)(input logic clk, rst_n, input logic [N*W-1:0] d, input logic [N-1:0] v, output logic [W-1:0] q [N-1:0], output logic [N-1:0][W-1:0] x);
  genvar i; generate for (i=0;i<N;i=i+1) begin : gen reg [W-1:0] r; always @(posedge clk or negedge rst_n) if (~rst_n) r <= {W{1'b0}}; else if (v[i]) r <= d[(i+1)*W-1 -: W]; assign q[i] = r; end endgenerate
  assign x = {gen[3].r, gen[2].r, gen[1].r, gen[0].r};
endmodule
