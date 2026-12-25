module mt80010(input clk, input we, input [16:0] a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [80010];
  initial for (int i = 0; i < 80010; i++) m[i] = 0;
  always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end
endmodule
