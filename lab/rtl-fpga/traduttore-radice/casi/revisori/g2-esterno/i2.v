module t(input clk, input a, input [3:0] x, output [3:0] z); reg [3:0] m;
 function automatic [3:0] f(input a, input [3:0] x); if (a) f = x; endfunction always @(posedge clk) m <= f(a,x); assign z = m; endmodule
