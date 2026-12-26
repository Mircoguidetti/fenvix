// h11 array of params select
module c #(parameter int A = 0, parameter bit [3:0] B = 0)(input [7:0] a, output [7:0] o); assign o = a + A + B; endmodule
module t(input [7:0] a, output [31:0] g, h); localparam int T [4] = '{10, 20, 30, 40}; localparam bit [3:0][3:0] U = 16'h4321; for (genvar i=0;i<4;i++) c #(T[i], U[i]) u(a, g[8*i +: 8]); assign h = {8'(a+44), 8'(a+33), 8'(a+22), 8'(a+11)}; endmodule
