module t(input [3:0] a, output logic y); typedef enum {A0,B0} e; function f(input x); f = x ^ a[A0]; endfunction always @* y = f(a[B0]); endmodule
