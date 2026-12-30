module u02 #(parameter N = 128, W = 16) (input logic clk, iv, input logic [N-1:0] m, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q); // expansion with a counter
  always_ff @(posedge clk) if (iv) begin automatic int k = 0; for (int i = 0; i < N; i++) if (m[i]) begin q[i] <= d[k]; k++; end else q[i] <= '0; end
endmodule
