module sub #(parameter N=5)(input clk, input [7:0] d, output logic [N-1:0] q);
  always_ff @(posedge clk) for (int i = 0; i < N; i = i + 1) q[i] <= i == 0 ? d[0] : q[i-1];
endmodule
module p2(input clk, input [7:0] d, output logic [4:0] q, output logic [99:0] r);
  sub #(5) a(.*); sub #(100) b(.clk, .d, .q(r));
endmodule
