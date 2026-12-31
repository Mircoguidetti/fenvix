
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
typedef enum logic [1:0] {A, B, C, D} e_t; e_t s; always_ff @(posedge clk) if (rst) s <= A; else if (en) s <= s.next(); assign y = {30'b0, s};
endmodule
