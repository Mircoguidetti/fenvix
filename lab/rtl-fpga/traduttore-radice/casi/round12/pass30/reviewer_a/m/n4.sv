module n4(input clk, input we, input [9:0] a, input [7:0] d, input [8:0] b, output reg [7:0] y);
  logic [7:0] m [1:300];
  always_ff @(posedge clk) begin if (we) m[a[8:0]] <= d; y <= m[b]; end
endmodule
