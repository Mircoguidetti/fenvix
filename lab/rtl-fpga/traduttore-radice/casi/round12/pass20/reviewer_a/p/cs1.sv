
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef enum logic [1:0] {A, B, C} t_t; t_t x; always_comb begin x = A; o = $cast(x, a[1:0]); o += x * 16; end assign e = a[1:0] == 3 ? 0 : 1 + a[1:0] * 16;
endmodule
