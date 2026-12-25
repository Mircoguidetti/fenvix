// popcount used as a position in a vector, long chain of adds
module a01(input clk, input [1499:0] d, input [4095:0] v, input we, output reg q, output reg [7:0] b);
  reg [11:0] n; integer i;
  always @* begin n = 0; for (i = 0; i < 1500; i = i + 1) n = n + {11'b0, d[i]}; end
  always @(posedge clk) if (we) begin q <= v[n]; b <= v[n +: 8]; end
endmodule
