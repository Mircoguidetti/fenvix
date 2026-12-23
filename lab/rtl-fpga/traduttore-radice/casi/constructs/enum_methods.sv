module enum_methods(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  typedef enum logic [1:0] {A, B, C} t; t s; always_ff @(posedge clk) begin s <= s.next(); q <= s; end
endmodule

