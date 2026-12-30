module b5 #(parameter N = 32, W = 512)(input clk, input [N-1:0] v, input [N-1:0][4:0] ds, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, output logic [N-1:0] ov);
 logic [N-1:0][W-1:0] x; logic [N-1:0] y; always_comb begin x = '0; y = '0; for (int o = 0; o < N; o++) for (int i = 0; i < N; i++) if (v[i] && ds[i] == o) begin x[o] |= d[i]; y[o] = 1; end end always_ff @(posedge clk) begin q <= x; ov <= y; end
endmodule
