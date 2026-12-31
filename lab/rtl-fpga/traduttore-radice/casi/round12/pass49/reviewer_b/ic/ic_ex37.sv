//C clk=2
module ic_ex37(input clk, input [31:0] a0, input signed [64:0] a1, input signed [7:0] a2, input [62:0] a3, output [63:0] ow0, output [31:0] ow1, output [0:0] ow3);
  logic [63:0] w0; assign w0 = {64{(&a1[52:51])}};
  logic signed [31:0] w1; assign w1 = 32'(a2);
  logic [69:0] w2; always_ff @(posedge clk) w2 <= 70'((w0) * 3);
  logic [0:0] w3; always_ff @(posedge clk) w3 <= ~a0[1];
  logic [1:0] w4; always_ff @(posedge clk) w4 <= (~a1[19] ? (({w3[0:0], 1'h0} ^ (a1[47:46] << 3)) & ((a0[31:30] >> 0) >> 0)) : (a1[23:22] >> 1));
  assign ow0 = w0, ow1 = w1, ow3 = w3;
endmodule
