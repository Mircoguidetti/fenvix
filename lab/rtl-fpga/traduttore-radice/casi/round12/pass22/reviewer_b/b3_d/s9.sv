primitive mx(o,s,a,b); output o; input s,a,b; table 0 0 ? : 0; 0 1 ? : 1; 1 ? 0 : 0; 1 ? 1 : 1; x 0 0:0; x 1 1:1; endtable endprimitive
module t(input clk, input [7:0] a, output [1:0] y,e); mx m(y[0],a[0],a[1],a[2]); mx #2 m1(y[1],a[3],a[1],a[2]); assign e={a[3]?a[2]:a[1],a[0]?a[2]:a[1]}; endmodule
