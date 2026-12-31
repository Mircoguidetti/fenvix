typedef struct { logic [7:0] x; logic c; } u_t;
module ustruct_fn (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
function automatic u_t f(input logic [7:0] k); f.x = k + 1; f.c = &k; endfunction u_t r; always_comb r = f(d[7:0]); assign y = {r.c, r.x};
endmodule
