//C clk=2
module ic_ex57(input clk, input signed [2:0] a0, input [30:0] a1, input [7:0] a2, input signed [89:0] a3, output [0:0] ow1, output [7:0] ow2, output [32:0] ow7, output [0:0] ow8, output [7:0] ow9);
  logic [0:0] w0; assign w0 = !a2[7];
  logic [0:0] w1; assign w1 = ((^w0[0:0]) ^ ((!w0[0] & (~w0[0] | a2[7])) ? (a0[2:0] == 3'h5) : (a1[11] ~^ (1'(a2 >> 5) >= 1'(a2 >> 2)))));
  logic [7:0] w2; assign w2 = 8'(a0);
  logic [69:0] w3; assign w3 = (({(a3[83:77] % 7'd66), (!a1[30] ? 63'(a1) : 63'(w2))} | {70{w1[0]}}) - (((a3[71:2] >> a2[5:1]) | 70'(w2)) ^ {25'((a3) >>> 1), 45'($unsigned(w1) - 3)}));
  logic [63:0] w4; assign w4 = 64'(a1);
  logic signed [31:0] w5; assign w5 = 32'(w3 >> 35);
  logic [63:0] w6; assign w6 = 64'(w1);
  logic [32:0] w7; assign w7 = (33'(w1) >> w5[19:18]);
  logic [0:0] w8; assign w8 = w7[8];
  logic signed [7:0] w9; always_ff @(posedge clk) w9 <= {8{!w0[0]}};
  assign ow1 = w1, ow2 = w2, ow7 = w7, ow8 = w8, ow9 = w9;
endmodule
