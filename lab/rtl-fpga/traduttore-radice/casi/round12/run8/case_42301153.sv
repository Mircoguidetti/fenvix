//C clk=2,ck2=6@1
module case_42301153(input clk, input ck2, input [8:0] a, input [8:0] b, input [3:0] s, output [98:0] z);
  reg [8:0] g; task tk(input [8:0] p); begin if (p[0]) g = p; else g = g + 1; end endtask
  function [8:0] fn(input [8:0] p, input q); reg [8:0] t; begin t = p ^ 9'd293; if (q) t[0] = p[1]; if (p[1]) fn = t + q; end endfunction
  reg [8:0] o1;
  reg [8:0] t1;
  reg [8:0] o2;
  reg [8:0] t2;
  reg [8:0] o3;
  reg [8:0] p3;
  reg [8:0] o4;
  reg [8:0] p4;
  reg [8:0] t4;
  wire [8:0] w5;
  always @(a) begin o4 = ((o1[5] ? a : p3) - o3); p4 = ((s[0] ? o1 : a) | (o3 - b)); t4 = ((o3 - t1) ^ o1); if ((t4 == p3)) begin if (s[1]) begin o4 = (((o1 < t1) ? t4 : o2) & b); end end else begin t4 = o3; o4 = o2; end end
  always @(posedge clk) begin  t2 = (t1 ^ o2); if (s[1]) begin o2 <= (((o2 == t1) ? b : t1) | (t1 + o2)); end t2 = fn(t2, s[0]); end
  always @(t1 or o1 or b) begin o3 = a; p3 = ((s[2] ? b : o2) | o2); o3 = ((t1 ^ p3) - o3); end
  assign w5 = fn((o1 ^ o4), o3[7]);
  always @(posedge clk) begin  if ((t1 == o1)) begin t1 = b; end end
  assign z = {a, b, o1, t1, o2, o3, p3, o4, p4, t4, w5};
endmodule
