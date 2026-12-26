primitive mx(o,s,a,b); output o; input s,a,b; table 0 0 ? : 0; 0 1 ? : 1; 1 ? 0 : 0; 1 ? 1 : 1; x 0 0:0; x 1 1:1; endtable endprimitive
module t(input clk, input [2:0] a, output y, output reg q, p);
  wire g; wire h;
  mx  #3 m1(g, a[0], a[1], a[2]);
  assign y = g;
  always @(posedge clk) q <= g;
endmodule
module t2(input clk, input [2:0] a, output y);
  buf #3 m1(y, a[0]);
endmodule
