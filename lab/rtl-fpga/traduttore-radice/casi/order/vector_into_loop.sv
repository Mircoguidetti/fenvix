interface Mu4(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; q <= x ^ 6'h2a; end
endinterface
module vector_into_loop(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [9:0] p);
  wire [3:0] k1;
  assign k1[3] = (sel | en) & k1[2];
  assign k1[0] = d[5] | en;
  assign k1[1] = en | k1[0];
  assign k1[2] = en ^ k1[1];
  Mu4 u4(.c(clk), .x(d)); wire [5:0] u4_y = u4.q; wire u4_k = u4.n[1];
  reg a5 = 0; 
  assign h9 = u4_y[1] & h10;
  assign h10 = (~a5) | h9;
  assign h14 = en | h13;
  assign h13 = k1[3] & h14;
  reg [5:0] q15 = 6'd0;
  assign o = {q15}; assign p = {en, sel, k1[1], k1[3], u4_k, a5, h9, h10, h13, h14};
endmodule
