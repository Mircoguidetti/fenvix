primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_fe1(input [15:0] v, output logic [15:0] y); logic [3:0] m [1:0][0:1]; always_comb begin y = 0; {m[1][0], m[1][1], m[0][0], m[0][1]} = v; foreach (m[i, j]) y = (y << 4) | m[i][j]; end endmodule //S v=4660 //O y //W 1234
