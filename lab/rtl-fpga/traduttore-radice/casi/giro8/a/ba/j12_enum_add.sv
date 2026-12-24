module j12_enum_add(input clk, input [1:0] a, output reg [7:0] q); typedef enum logic [1:0] {A, B, C} e; e s; always_ff @(posedge clk) begin s <= e'(a); q <= s + C; end endmodule
