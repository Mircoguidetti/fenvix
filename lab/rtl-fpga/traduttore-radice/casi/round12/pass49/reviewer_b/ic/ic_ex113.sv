//C clk=2
module ic_ex113(input clk, input [89:0] a0, input [127:0] a1, input signed [64:0] a2, input [15:0] a3, output [15:0] ow0, output [0:0] ow1, output [39:0] ow11);
  logic signed [15:0] w0; always_ff @(posedge clk) w0 <= ((~a2[37:22]) - a0[24:9]);
  logic [0:0] w1; assign w1 = (^a1[82:31]);
  logic signed [4:0] w2; always_ff @(posedge clk) w2 <= 5'((w0[3:1] > 3'(a1 >> 51)));
  logic signed [15:0] w3; always_ff @(posedge clk) w3 <= 16'(w2);
  logic [69:0] w4; assign w4 = ((70'(a2) >> 52) & 70'($signed(a2) >>> 35));
  logic [7:0] w5; assign w5 = (~(-(((a1[24:17] << w3[6:2]) | (8'(w3 >> 8) >>> 2'(a0 >> 78))))));
  logic [1:0] w6; always_ff @(posedge clk) w6 <= {((|a2[41:40]) ? (~(w5[0:0] ^ a1[88:88])) : ((w0[14] ~^ ((4'(w3 >> 2) == 4'd1) ? (a0[16] && (w1[0] | a1[57])) : ~w4[45])) ? (1'd0 | a2[18:18]) : (w1[0] ? a3[3:3] : 1'd0))), (((a3[1:1] >>> 2) - (~1'd0)) >>> 0)};
  logic [69:0] w7; assign w7 = 70'(a3);
  logic signed [69:0] w8; always_ff @(posedge clk) w8 <= ((((-(70'(w0))) % 70'd99) | (a0[22] ? (~70'(a2)) : (-(70'(a2))))) ^ 70'(((8'(w0 >> 1) > 8'd238) && w1[0])));
  logic signed [69:0] w9; always_ff @(posedge clk) w9 <= 70'(w7[46]);
  logic signed [15:0] w10; assign w10 = w3[15:0];
  logic [39:0] w11; assign w11 = {40{(w3[8:0] <= w0[11:3])}};
  assign ow0 = w0, ow1 = w1, ow11 = w11;
endmodule
