module z08(input clk, input [2:0] p, input [7:0] d, output reg [31:0] v, output reg [95:0] w);
  always_comb begin v = 0; v[p -: 8] = d; w = 0; w[p -: 8] = d; end
endmodule
