//C clk=2,ck2=6@1
module case_63200393(input clk, input ck2, input [1:0] a, input [1:0] b, input [3:0] s, output [11:0] z);
  reg [1:0] g; task tk(input [1:0] p); begin if (p[0]) g = p; else g = g + 1; end endtask
  function [1:0] fn(input [1:0] p, input q); reg [1:0] t; begin t = p ^ 2'd1; if (q) t[0] = p[1]; if (p[1]) fn = t + q; end endfunction
  reg [1:0] o1;
  reg [1:0] t1;
  reg [1:0] m1 [0:1];
  wire [1:0] w2;
  reg [1:0] o3;
  reg [1:0] t3;
  assign w2 = fn(o1, b[0]);
  always @(posedge clk) begin  t3 = fn((~b), a[0]); t3 = fn((o1 ^ o3), a[1]); o3 <= w2; end
  always @(posedge clk) begin  m1[0] = o1; end
  assign z = {a, b, o1, w2, o3, t3};
endmodule
