//C clk=2
module ic_ex167(input clk, input [0:0] a0, input signed [0:0] a1, input [7:0] a2, input [0:0] a3, output [4:0] ow2, output [0:0] ow3, output [69:0] ow6, output [69:0] ow7, output [63:0] ow8);
  logic [7:0] w0; always_comb begin w0 = 8'($signed(a1) * 4); if (a0[0]) w0 = a2[7:0]; end
  logic [4:0] w1; assign w1 = (~({2'(a0), 3'(a3)} + 5'(a3)));
  logic signed [4:0] w2; assign w2 = {5{a0[0]}};
  logic signed [0:0] w3; assign w3 = (a1[0:0] < a1[0:0]);
  logic [31:0] w4; assign w4 = (~{32{(a0[0:0] > 1'h1)}});
  logic [63:0] w5; always_ff @(posedge clk) w5 <= (64'(a1) + {((&w3[0:0]) ? (~2'(w3)) : 2'(w2 >> 2)), (62'((&w0[6:6])) >>> 18)});
  logic [69:0] w6; assign w6 = 70'd0;
  logic [69:0] w7; always_comb begin w7 = ((-(70'($unsigned(w5) * 1))) & 70'(a3)); if ((|a0[0:0])) w7 = (w6[69:0] ^ {70{(w4[17] ^ (|w3[0:0]))}}); end
  logic [63:0] w8; assign w8 = {(({w2[1:1], w6[52:51]} >>> 0) - 3'(a0)), 61'(a0)};
  assign ow2 = w2, ow3 = w3, ow6 = w6, ow7 = w7, ow8 = w8;
endmodule
