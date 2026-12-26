// n13 hier function call into instance
module sub(input [7:0] k); function automatic [7:0] f(input [7:0] x); return x + k; endfunction endmodule
module t(input [7:0] a, output logic [7:0] g, h); sub u(8'd4); sub v(8'd6); assign g = u.f(a) + v.f(a); assign h = a + a + 10; endmodule
