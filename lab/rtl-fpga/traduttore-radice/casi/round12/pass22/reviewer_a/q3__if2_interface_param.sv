// if2 interface param
interface i_t #(parameter W = 4); logic [W-1:0] x; function automatic [7:0] f(); return x + 1; endfunction endinterface
module sub(i_t p, output [7:0] o); assign o = p.f() + p.W; endmodule
module t(input [7:0] a, output [7:0] g, h); i_t #(6) i(); assign i.x = a; sub u(i, g); assign h = 8'(a[5:0]) + 7; endmodule
