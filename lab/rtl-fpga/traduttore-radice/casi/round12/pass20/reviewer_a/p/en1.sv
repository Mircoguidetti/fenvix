
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef enum logic [2:0] {A = 1, B, C = 6, D} t_t; t_t x; always_comb begin x = A; if (c) x = C; x = x.next(); o = x; end assign e = c ? 7 : 2;
endmodule
