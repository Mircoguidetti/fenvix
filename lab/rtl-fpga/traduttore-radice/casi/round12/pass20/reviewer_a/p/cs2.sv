
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef enum logic [1:0] {A, B, C, D} t_t; t_t x; always_comb begin $cast(x, a[1:0]); o = x; end assign e = a[1:0];
endmodule
