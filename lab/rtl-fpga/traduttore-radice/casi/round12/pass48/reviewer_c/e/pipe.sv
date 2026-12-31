module t #(parameter N = 16) (input logic clk, input logic [N-1:0][15:0] a, output logic [N-1:0][15:0] q);
  logic [N-1:0][15:0] p1, p2; for (genvar i = 0; i < N; i++) begin : g always_ff @(posedge clk) begin p1[i] <= a[i] * 16'd3; p2[i] <= p1[i] + 16'd1; q[i] <= p2[i]; end end
endmodule
