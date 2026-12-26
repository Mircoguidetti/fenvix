
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef enum {A, B, C} t_t; t_t x; always_comb begin x = t_t'(a[1:0]); o = x inside {A, B}; end assign e = a[1:0] < 2;
endmodule
