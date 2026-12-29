module b(input a, input [1:0] k, output [1:0] y); assign y={a,a}^k; endmodule
module t(input [3:0] a, input [7:0] k, output [7:0] y, z); b u[0:3](a,k,y); b w[3:0](.a(a),.k(k[1:0]),.y(z)); endmodule
