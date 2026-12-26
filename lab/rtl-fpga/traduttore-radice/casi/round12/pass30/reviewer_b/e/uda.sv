// t - clk=2
primitive mux2(o,a,b,s); output o; input a,b,s; table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; 0 0 x : 0; 1 1 x : 1; endtable endprimitive
module t(input clk, input [3:0] a,b, input s, output [3:0] y, output reg [3:0] q, output n); mux2 m0(y[0],a[0],b[0],s), m1(y[1],a[1],b[1],s), m2(y[2],a[2],b[2],s), m3(y[3],a[3],b[3],s); nand (n,y[0],y[1],y[2]); always @(posedge clk) q<=y; endmodule
