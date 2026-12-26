
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef enum logic [2:0] {A = 1, B, C = 6, D} t_t; t_t x; always_comb begin x = c ? D : B; o = x.next(2) + x.num() * 16 + x.first() * 256 + x.last() * 4096; end assign e = (c ? 2 : 7) + 64 + 256 + 7 * 4096;
endmodule
