// if3 $bits(p.x)
interface i_t #(parameter W = 4); logic [W-1:0] x; endinterface
module sub(i_t p, output [7:0] o); localparam B = $bits(p.x); assign o = B + p.x; endmodule
module t(input [7:0] a, output [7:0] g, h); i_t #(6) i(); assign i.x = a; sub u(i, g); assign h = 8'(a[5:0]) + 6; endmodule
