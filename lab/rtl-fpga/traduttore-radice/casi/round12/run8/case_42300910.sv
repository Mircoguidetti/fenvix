//C clk=2
module case_42300910(input clk, input ck2, input [1:0] a, input [1:0] b, input [3:0] s, output [17:0] z);
  reg [1:0] g; task tk(input [1:0] p); begin if (p[0]) g = p; else g = g + 1; end endtask
  function [1:0] fn(input [1:0] p, input q); reg [1:0] t; begin t = p ^ 2'd2; if (q) t[0] = p[1]; if (p[1]) fn = t + q; end endfunction
  reg [1:0] o1;
  reg [1:0] p1;
  reg [1:0] t1;
  reg [1:0] o2;
  reg [1:0] t2;
  wire [1:0] w3;
  reg [1:0] o4;
  reg [1:0] p4;
  reg [1:0] t4;
  wire [1:0] w5;
  assign w3 = ((s[2] ? o2 : a) + (~o1));
  always @(posedge clk) begin  if (s[0]) begin p4 <= ((p1 + w3) - p1); o4 <= (o2 & t4); end if (p1[0]) begin if (s[3]) begin p4[1] <= s[2]; end else begin p4[1] <= (o2 == a); end end o4 <= fn(o4, s[1]); p4 <= o1; end
  assign w5 = fn((o2 ^ w3), s[3]);
  always @(posedge clk) begin  o2 <= fn(((b < o1) ? o2 : a), s[3]); t2 = b; tk(o1); o2 <= g; end
  always @(posedge clk) begin  o1 <= (b ^ (s[1] ? p1 : o1)); o1 <= 2'd2; p1 <= (2'd0 + (b ^ t1)); end
  assign z = {a, b, o1, p1, o2, w3, o4, p4, w5};
endmodule
