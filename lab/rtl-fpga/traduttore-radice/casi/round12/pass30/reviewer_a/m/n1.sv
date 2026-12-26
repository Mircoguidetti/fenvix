module n1(input clk, input we, input [8:0] a, input [8:0] b, input [7:0] d, output reg [7:0] y);
  logic [7:0] m [1:300];
  always_ff @(posedge clk) begin if (we) m[a] <= d; y <= m[b]; end
endmodule
