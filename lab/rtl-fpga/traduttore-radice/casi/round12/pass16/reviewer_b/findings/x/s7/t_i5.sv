module drv(input [3:0] a, output [3:0] o); assign o = a + 1; endmodule
module t_i5(input [2:0] i, input [3:0] d, output logic [3:0] y); function automatic [3:0] f(input [2:0] k, input [3:0] v); logic [3:0] m; m = 0; m[k] = v[0]; return m; endfunction assign y = f(i, d); endmodule //S i=5,d=7 //O y //W 0
