
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
typedef enum logic [1:0] {A, B, C} e_t; e_t s; always_ff @(posedge clk) if (rst) s <= e_t'(0); else s <= e_t'(s + 1); assign y = s == s.last();
endmodule
