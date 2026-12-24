//C clk=2
module case_42300620(input clk, input ck2, input [3:0] a, input [3:0] b, input [3:0] s, output [31:0] z);
  reg [3:0] g; task tk(input [3:0] p); begin if (p[0]) g = p; else g = g + 1; end endtask
  function [3:0] fn(input [3:0] p, input q); reg [3:0] t; begin t = p ^ 4'd12; if (q) t[0] = p[1]; if (p[1]) fn = t + q; end endfunction
  reg [3:0] o1;
  reg [3:0] t1;
  wire [3:0] w2;
  reg [3:0] o3;
  reg [3:0] p3;
  reg [3:0] t3;
  reg [3:0] o4;
  reg [3:0] t4;
  reg [3:0] o5;
  reg [3:0] t5;
  always @(posedge clk) begin  t4 = fn((~p3), s[1]); if (s[2]) begin t4 = ((b | o3) + b); end else begin o4 <= ((t4 + w2) - (b & b)); t4 = w2; end end
  always_latch begin o5 = (w2[3] ? (o4 | w2) : 4'd5); t5 = ((~o1) & (o4 | a)); t5 = (b ^ (o4 - o1)); if (w2[3]) begin o5 = ((o3 & o4) + (~b)); if (s[3]) begin o5 = ((p3 ^ a) | 4'd3); t5 = o5; end else begin o5[1] = o3[2]; end o5 = (b - o1); end else begin o5 = o4; o5 = w2; t5 = (4'd7 & (o3 & o4)); end t5 = w2; o5 = ((o4 & a) - (o3 ^ t5)); end
  always @(posedge clk) begin  p3 <= ((~a) | (~b)); t3 = 4'd15; end
  assign w2 = fn((s[0] ? o1 : b), s[2]);
  always @(posedge clk) begin  if (s[1]) begin t1 = fn(t1, s[1]); end o1 <= (~(b & t1)); end
  assign z = {a, b, o1, w2, o3, p3, o4, o5};
endmodule
