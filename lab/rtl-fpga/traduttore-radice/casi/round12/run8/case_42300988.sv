//C clk=2,ck2=6@1
module case_42300988(input clk, input ck2, input [3:0] a, input [3:0] b, input [3:0] s, output [23:0] z);
  reg [3:0] g; task tk(input [3:0] p); begin if (p[0]) g = p; else g = g + 1; end endtask
  function [3:0] fn(input [3:0] p, input q); reg [3:0] t; begin t = p ^ 4'd8; if (q) t[0] = p[1]; if (p[1]) fn = t + q; end endfunction
  reg [3:0] o1;
  reg [3:0] t1;
  reg [3:0] o2;
  reg [3:0] p2;
  reg [3:0] t2;
  always @(posedge clk) begin  if (b[1]) begin p2 <= b; t2 = t1; if (s[2]) begin t2 = ((a & t2) & 4'd10); end end else begin if (s[2]) begin o2[0] <= s[1]; end end t2[0] = (b < p2); p2 <= (s[3] ? (o1 - o1) : o1); end
  always @(posedge clk) begin  o1 <= a; if (s[0]) begin o1 <= (~t1); end else begin t1 = fn(b, s[0]); tk(b); o1 <= g; o1 <= (b & (o1 | o1)); end if ((o1 == t1)) begin if ((a < t1)) begin t1 = (b | 4'd13); o1 <= (~(a & t1)); end else begin o1 <= (a + (o1 ^ b)); o1 <= fn(o1, s[1]); end t1 = ((b & o1) ^ (a + t1)); end else begin t1 = (a - 4'd1); end end
  assign z = {a, b, o1, t1, o2, p2};
endmodule
