module g1(input clk, input d, e, y, z, output o);
  logic m1 [0:3] = '{default: 1}; always @* begin if (d) m1[3] = e; m1[2] = e; end 
  assign o = m1[{z,y}];
endmodule
module g3(input clk, input d, e, y, z, output o);
  logic m1 [0:3]; always @* begin if (d) m1[3] = e; end 
  assign o = m1[{z,y}];
endmodule
module g4(input clk, input d, input [7:0] e, input y, z, output [7:0] o);
  logic [7:0] m1 [0:3]; always_latch begin if (d) m1[3] = e; end always_latch if (!d) m1[2] = e;
  assign o = m1[{z,y}];
endmodule
module g5(input clk, input d, input [7:0] e, input y, z, output [7:0] o);
  logic [7:0] m1 [0:3]; always_latch begin if (d) m1[3] = e; end always_comb m1[2] = e;
  assign o = m1[{z,y}];
endmodule
module g6(input clk, input d, input [7:0] e, input y, z, output [7:0] o);
  logic [7:0] m1 [0:3]; always_latch begin if (d) m1[3] = e; else m1[3] = m1[3]; end always_comb m1[2] = e;
  assign o = m1[{z,y}];
endmodule
module g2(input clk, input d, e, y, z, output o);
  logic [3:0] m1 = 15; always @* begin if (d) m1[3] = e; m1[2] = e; end 
  assign o = m1[{z,y}];
endmodule
