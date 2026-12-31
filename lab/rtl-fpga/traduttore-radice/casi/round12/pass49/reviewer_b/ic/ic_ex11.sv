//C clk=2
module ic_ex11(input clk, input [30:0] a0, input signed [32:0] a1, input [127:0] a2, input signed [63:0] a3, output [69:0] ow0, output [15:0] ow3, output [4:0] ow8);
  logic [69:0] w0; assign w0 = ((({65'(a1), a1[4:0]} % 70'd81) & ((&a3[61:32]) ? (70'd1 & 70'(a3)) : 70'(a3))) >> 67);
  logic [15:0] w1; assign w1 = 16'((~^a1[14:1]));
  logic signed [39:0] w2; always_ff @(posedge clk) w2 <= 40'd0;
  logic [15:0] w3; assign w3 = (({16{((^2'(a0 >> 19)) && !w1[4])}} >> 17) | (-((~{5'h1a, a2[68:58]}))));
  logic [0:0] w4; assign w4 = (~&28'(a0 >> 3));
  logic [32:0] w5; assign w5 = (-((((33'(w3) + a2[72:40]) ^ (33'(w0 >> 33) | a3[33:1])) << a3[52:51])));
  logic signed [99:0] w6; always_ff @(posedge clk) w6 <= {{(3'd0 % 3'd5), (~(!a2[33] ? w3[14:2] : 13'h16f3))}, {65'(w1), a2[33:15]}};
  logic [0:0] w7; always_comb begin w7 = ~a1[31]; if ((~^a0[24:6])) w7 = 1'($signed(w1) * 1); end
  logic [4:0] w8; always_comb begin w8 = ((~(5'd1 ^ (5'd1 % 5'd13))) ^ a1[9:5]); if ((&w5[32:0])) w8 = w2[20:16]; end
  assign ow0 = w0, ow3 = w3, ow8 = w8;
endmodule
