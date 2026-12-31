//C clk=2
module ic_ex23(input clk, input signed [7:0] a0, input [64:0] a1, input [64:0] a2, input signed [63:0] a3, output [39:0] ow3, output [63:0] ow4, output [0:0] ow5);
  logic [99:0] w0; assign w0 = (100'(a0) >> 27);
  logic signed [4:0] w1; always_ff @(posedge clk) w1 <= {5{1'b1}};
  logic signed [63:0] w2; always_ff @(posedge clk) w2 <= (-(64'd0));
  logic signed [39:0] w3; assign w3 = (-((a0[7] ? (a2[47:8] >> 17) : ((~40'hfcd43de144) >> a0[7:3]))));
  logic [63:0] w4; assign w4 = a3[63:0];
  logic [0:0] w5; always_ff @(posedge clk) w5 <= (|a1[60:11]);
  assign ow3 = w3, ow4 = w4, ow5 = w5;
endmodule
