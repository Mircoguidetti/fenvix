module mt79990(input clk, input we, input [16:0] a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [79990];
  initial for (int i = 0; i < 79990; i++) m[i] = 0;
  always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end
endmodule
