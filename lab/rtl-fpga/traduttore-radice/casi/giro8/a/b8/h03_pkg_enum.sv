package p; typedef enum logic [1:0] {A, B, C} e; endpackage
module h03_pkg_enum(input clk, input [1:0] a, output reg [7:0] q); p::e s; always_ff @(posedge clk) begin case (s) p::A: s <= p::B; p::B: s <= a[0] ? p::C : p::A; default: s <= p::A; endcase q <= s + p::C; end endmodule
