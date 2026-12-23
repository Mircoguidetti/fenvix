module enum_cast(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  typedef enum logic [1:0] {A = 1, B = 3, C = 2} t; t s; always_ff @(posedge clk) begin s <= t'(i); q <= s == B; end
endmodule

