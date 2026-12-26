// rt2 fn name partial then return
module t(input [7:0] a, output logic [7:0] g, h); function automatic [7:0] f(input [7:0] x); f = x; f[0] = 1; if (x[1]) return f + 1; f[7:4] = f[3:0]; endfunction assign g = f(a); assign h = a[1] ? (a | 1) + 8'd1 : {a[3:1], 1'b1, a[3:1], 1'b1}; endmodule
