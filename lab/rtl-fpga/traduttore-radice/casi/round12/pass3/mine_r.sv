module r1(input clk, input [3:0] a, b, s, output reg [3:0] o2);
  function [3:0] fn(input [3:0] p, input q); reg [3:0] t; begin t = p ^ 4'd8; if (p[1]) fn = t + q; end endfunction
  reg [3:0] m2 [0:1];
  always @(s or a) begin o2 = b; m2[0] = fn(4'd0, s[1]); m2[1] = a; if (m2[s[3]] == b) o2 = 4'd15; end
endmodule
module r2(input clk, input [3:0] a, b, s, output reg [3:0] o2);
  reg [3:0] m2 [0:1];
  always @(s or a) begin o2 = b; m2[0] = 0; m2[1] = a; if (m2[s[3]] == b) o2 = 4'd15; end
endmodule
module r3(input clk, input [3:0] a, b, s, output reg [3:0] o2);
  function [3:0] fn(input [3:0] p, input q); reg [3:0] t; begin t = p ^ 4'd8; if (p[1]) fn = t + q; end endfunction
  always @(posedge clk) o2 = fn(4'd0, s[1]);
endmodule
module r4(input clk, input [3:0] a, b, s, output [3:0] o2);
  function [3:0] fn(input [3:0] p, input q); reg [3:0] t; begin t = p ^ 4'd8; if (p[1]) fn = t + q; end endfunction
  assign o2 = fn(4'd0, s[1]) ^ a;
endmodule
