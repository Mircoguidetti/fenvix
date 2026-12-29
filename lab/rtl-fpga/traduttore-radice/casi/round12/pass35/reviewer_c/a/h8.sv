module t(input [3:0] a, output logic y); localparam P=3; function f(input x); f = x ^ a[P-1]; endfunction always @* y = f(a[P]); endmodule
