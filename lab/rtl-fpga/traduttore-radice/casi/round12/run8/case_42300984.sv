//C clk=2
module case_42300984(input clk, input ck2, input [3:0] a, input [3:0] b, input [3:0] s, output [23:0] z);
  reg [3:0] g; task tk(input [3:0] p); begin if (p[0]) g = p; else g = g + 1; end endtask
  function [3:0] fn(input [3:0] p, input q); reg [3:0] t; begin t = p ^ 4'd8; if (q) t[0] = p[1]; if (p[1]) fn = t + q; end endfunction
  reg [3:0] o1;
  reg [3:0] p1;
  reg [3:0] o2;
  reg [3:0] t2;
  reg [3:0] m2 [0:1];
  reg [3:0] o3;
  reg [3:0] t3;
  always @(posedge clk) begin  tk((p1[0] ? (s[3] ? b : a) : o1)); o1 <= g; o1 <= o1; o1 <= o1; tk(o1); p1 <= g; end
  always @(s or a) begin o2 = (b - p1); t2 = ((o1 ^ o1) & b); m2[0] = fn((p1 - p1), s[1]); m2[1] = ((a ^ o1) - o1); t2 = ((s[1] ? b : p1) ^ (s[0] ? p1 : m2[1])); if ((m2[s[3]] == b)) begin o2 = 4'd15; if (s[1]) begin t2 = (o1 & (m2[s[0]][0] ? p1 : t2)); t2 = o2; end end else begin t2 = t2; end t2 = 4'd7; end
  always @(posedge clk) begin  if ((t3 == o3)) begin o3 <= (~o3); end else begin o3 <= b; t3 = b; end o3 <= 4'd14; t3 = o3; end
  assign z = {a, b, o1, p1, o2, o3};
endmodule
