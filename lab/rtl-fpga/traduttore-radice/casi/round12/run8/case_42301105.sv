//C clk=2
module case_42301105(input clk, input ck2, input [1:0] a, input [1:0] b, input [3:0] s, output [9:0] z);
  reg [1:0] g; task tk(input [1:0] p); begin if (p[0]) g = p; else g = g + 1; end endtask
  function [1:0] fn(input [1:0] p, input q); reg [1:0] t; begin t = p ^ 2'd1; if (q) t[0] = p[1]; if (p[1]) fn = t + q; end endfunction
  reg [1:0] o1;
  reg [1:0] t1;
  reg [1:0] o2;
  reg [1:0] t2;
  always @(posedge clk) begin  t2 = b; t2 = ((o1 ^ t2) ^ (a | b)); t2 = ((~o2) + (s[0] ? t2 : a)); end
  always @(posedge clk) begin  if ((a < t1)) begin if (s[3]) begin o1[1] <= s[1]; end if (b[0]) begin t1 = ((a & o1) + (s[3] ? b : o1)); tk(fn((b ^ b), (t1 < a))); o1 <= g; end else begin o1[0] <= s[1]; o1[0] <= s[1]; end o1 <= (a & (a[1] ? t1 : o1)); end else begin if (s[2]) begin o1[0] <= s[1]; end end t1[0] = s[2]; if (s[3]) begin tk(t1); o1 <= g; t1 = (((t1 < b) ? a : a) & (b | o1)); o1 <= ((b + b) - ((a == t1) ? t1 : o1)); end else begin o1 <= ((b - t1) - (o1 + b)); t1 = t1; end end
  assign z = {a, b, o1, o2, t2};
endmodule
