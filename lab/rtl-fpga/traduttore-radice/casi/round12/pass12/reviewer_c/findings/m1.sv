module m1(input clk, input we, input [16:0] a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [131072];
  initial for (int i = 0; i < 131072; i++) m[i] = 0;
  always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end
endmodule
