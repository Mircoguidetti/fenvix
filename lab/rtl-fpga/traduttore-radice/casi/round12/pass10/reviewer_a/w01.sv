module w01(input clk, input [31:0] d, input [2:0] p, output reg [95:0] v, output reg [31:0] q);
  always_comb begin v = 1; v[p -: 42] = 0; end
  always_ff @(posedge clk) q <= d;
endmodule
