module g1 #(parameter N = 64, W = 32)(input clk, input [N-1:0] v, input [N-1:0][5:0] ix, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, output logic [N-1:0] h, col);
 logic [N-1:0][W-1:0] o; logic [N-1:0] hit;
 always_comb begin o = '0; hit = '0; col = '0; for (int i = 0; i < N; i++) if (v[i]) begin if (hit[ix[i]]) col[i] = 1; o[ix[i]] = d[i]; hit[ix[i]] = 1; end end
 always_ff @(posedge clk) begin q <= o; h <= hit; end
endmodule
