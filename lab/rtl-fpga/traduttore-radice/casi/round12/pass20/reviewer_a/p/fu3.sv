
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef struct packed {logic v; logic [6:0] d;} t_t; function automatic t_t f(input t_t x); f = x; f.v = ~x.v; f.d++; endfunction assign o = f(a); assign e = {~a[7], 7'(a[6:0] + 1)};
endmodule
