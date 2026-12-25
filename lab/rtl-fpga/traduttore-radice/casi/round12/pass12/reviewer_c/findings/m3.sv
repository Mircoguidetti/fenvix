module m3(input clk, input we, input [15:0] a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [65536];
  initial for (int i = 0; i < 65536; i++) m[i] = 0;
  always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end
endmodule
