module fn1(input clk, input [8:0] a, b, input [3:0] s, output reg [8:0] o2);
  function [8:0] fn(input [8:0] p, input q); reg [8:0] t; begin t = p ^ 9'd293; if (q) t[0] = p[1]; if (p[1]) fn = t + q; end endfunction
  reg [8:0] t2;
  always @(posedge clk) begin t2 = a ^ o2; if (s[1]) o2 <= b; t2 = fn(t2, s[0]); end
endmodule
module fn2(input clk, input [8:0] a, b, input [3:0] s, output reg [8:0] o2, output reg [8:0] t2);
  function [8:0] fn(input [8:0] p, input q); reg [8:0] t; begin t = p ^ 9'd293; if (q) t[0] = p[1]; if (p[1]) fn = t + q; end endfunction
  always @(posedge clk) begin t2 = a ^ o2; if (s[1]) o2 <= b; t2 = fn(t2, s[0]); end
endmodule
