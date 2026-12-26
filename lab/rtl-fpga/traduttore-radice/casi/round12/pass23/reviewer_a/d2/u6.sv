//# u6
module t(input clk, input [7:0] d, output logic [31:0] o); 
typedef struct packed {logic [3:0][3:0] a; logic [15:0] b;} s;
function automatic s f(input int n); s z; z = 0; for (int i = 0; i < n; i++) z.a[i] = 4'(i+9); return z; endfunction
localparam P = f(5); assign o = P ^ d; endmodule
