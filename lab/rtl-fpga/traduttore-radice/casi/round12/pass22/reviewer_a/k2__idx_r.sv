// idx_r
module t(input [7:0] a, output [31:0] g, h); function automatic logic [31:0] f(input logic [31:0] x); logic [7:0] v; logic signed [2:0] i; v = 8'hf0; i = x; v[i] = ~v[i]; return v; endfunction assign g = f(a); assign h = a[2] ? 8'hf0 : 8'hf0 ^ (1 << a[1:0]); endmodule
