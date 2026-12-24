module r9_ricorsiva_clock(input clk, input [7:0] a, output [7:0] z, output reg [7:0] y);
 // a task kept by recursion in a clocked process, plus table
 reg [7:0] t [4]; initial for (int i=0;i<4;i++) t[i] = 8'(i*9+1); function automatic [7:0] mx(input [2:0] lo, input [2:0] n); logic [7:0] l, r; if (n==1) mx = t[lo[1:0]] ^ a; else begin l = mx(lo, n>>1); r = mx(lo+(n>>1), n>>1); mx = l > r ? l : r; end endfunction
 always @(posedge clk) y <= mx(0,4); assign z = y;
endmodule
