module t_k5(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] x); logic [7:0] q; q = {<<2{x}}; return q; endfunction assign y = f(a); endmodule //S a=27 //O y //W e4
