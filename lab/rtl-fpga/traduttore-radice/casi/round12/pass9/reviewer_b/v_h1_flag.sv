// smaller forms of the same thing
module t(input clk, input [63:0] a, b, input c, output o1, o2, o3, o4, output logic [7:0] o5, output o6, output o7);
  wire [64:0] d = {1'b0, a} - {1'b0, b}; wire [64:0] s = {a[0], a} + {1'b1, b}; 
  assign o1 = (d[64] ^ c) == a[1];
  assign o2 = d[64] == c;
  assign o3 = (s[64] ^ c) && b[2];
  assign o4 = (d[64] & c) ? a[3] : b[3];
  assign o5 = {8{s[64] ^ c}} & a[7:0];
  assign o6 = a < b;
  assign o7 = !(d[64] ^ c);
endmodule
