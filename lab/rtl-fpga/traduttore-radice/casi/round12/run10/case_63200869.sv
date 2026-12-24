//C clk=2
module case_63200869(input clk, input ck2, input [1:0] a, input [1:0] b, input [3:0] s, output [19:0] z);
  reg [1:0] g; task tk(input [1:0] p); begin if (p[0]) g = p; else g = g + 1; end endtask
  function [1:0] fn(input [1:0] p, input q); reg [1:0] t; begin t = p ^ 2'd0; if (q) t[0] = p[1]; if (p[1]) fn = t + q; end endfunction
  reg [1:0] o1;
  reg [1:0] p1;
  reg [1:0] t1;
  reg [1:0] o2;
  reg [1:0] p2;
  reg [1:0] t2;
  reg [1:0] o3;
  reg [1:0] m3 [0:1];
  wire [1:0] w4;
  reg [1:0] o5;
  reg [1:0] p5;
  reg [1:0] t5;
  assign w4 = p2;
  always @(posedge clk) begin  if ((p1 == p1)) begin t1 = a; p1 <= p1; end o1 <= ((p1 | t1) + (p1[1] ? o1 : b)); p1 <= 2'd1; tk(t1); o1 <= g; end
  always @(posedge clk) begin  if (s[0]) begin o5 <= (p2 + (s[3] ? b : p1)); end else begin t5[0] = o5[0]; o5 <= o3; end end
  always @* begin o3 = (o2 + o2); m3[0] = p2; m3[1] = ((a == a) ? (p2 | p1) : (s[3] ? p2 : o2)); m3[s[0]] = fn(2'd0, m3[s[2]][1]); o3 = (o2 ^ (m3[1] | b)); end
  always @(o1 or a or p1) begin  if (s[0]) begin o2 = 2'd2; if (o2[0]) begin t2 = fn((~a), a[0]); end else begin t2 = (2'd1 ^ (b[1] ? b : p1)); p2 = (~o2); end end end
  assign z = {a, b, o1, p1, o2, p2, o3, w4, o5, p5};
endmodule
