//C clk=2
module case_63200981(input clk, input ck2, input [3:0] a, input [3:0] b, input [3:0] s, output [39:0] z);
  reg [3:0] g; task tk(input [3:0] p); begin if (p[0]) g = p; else g = g + 1; end endtask
  function [3:0] fn(input [3:0] p, input q); reg [3:0] t; begin t = p ^ 4'd3; if (q) t[0] = p[1]; if (p[1]) fn = t + q; end endfunction
  reg [3:0] o1;
  reg [3:0] p1;
  reg [3:0] t1;
  wire [3:0] w2;
  reg [3:0] o3;
  reg [3:0] t3;
  reg [3:0] o4;
  reg [3:0] t4;
  wire [3:0] w5;
  reg [3:0] o6;
  always @(posedge clk) begin  p1 <= (s[2] ? (p1 + a) : (p1 ^ b)); t1[2] = s[0]; o1 <= (~4'd3); t1 = fn((a & a), s[3]); end
  always @* begin o3 = ((a < w2) ? fn(t1, (p1 < t1)) : (p1 ^ a)); t3 = a; if (s[3]) begin o3 = b; o3 = (fn(a, (o3 == t3)) & ((o3 < t1) ? w2 : t1)); end else begin o3 = ((o3 | w2) ^ a); if (s[2]) begin t3 = (a | b); t3 = w2; end end o3 = (p1[3] ? t1 : (o1 ^ p1)); t3 = (4'd14 + o3); o3 = fn((b | a), (a < w2)); end
  always @(posedge clk) begin  o4 <= (s[0] ? (s[3] ? o4 : t1) : (o3 | o1)); o4 <= (4'd10 - (o3 ^ t1)); t4 = t1; t4 = (o1[3] ? 4'd15 : (w2 ^ o1)); end
  always @(posedge clk) begin  if ((p1 < o6)) begin tk(4'd15); o6 <= g; if (s[2]) begin o6 <= fn(t1, t1[0]); o6 <= p1; end else begin tk(((o4 ^ o4) + (o1 & o6))); o6 <= g; end tk(((~o3) ^ (w2 - o1))); o6 <= g; end end
  assign w2 = ((o1 + a) ^ ((t1 < p1) ? p1 : p1));
  assign w5 = ((b ^ b) ^ b);
  assign z = {a, b, o1, p1, t1, w2, o3, o4, w5, o6};
endmodule
