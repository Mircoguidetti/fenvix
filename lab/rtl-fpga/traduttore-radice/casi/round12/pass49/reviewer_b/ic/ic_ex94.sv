//C clk=2
module ic_ex94(input clk, input signed [32:0] a0, input [62:0] a1, input signed [0:0] a2, input signed [31:0] a3, output [31:0] ow1, output [4:0] ow5);
  logic [1:0] w0; always_ff @(posedge clk) w0 <= {1'(a0 >> 10), 1'd1};
  logic [31:0] w1; always_ff @(posedge clk) w1 <= 32'(w0);
  logic [63:0] w2; assign w2 = (~64'd956543896);
  logic [99:0] w3; assign w3 = 100'((w0) * 50);
  logic signed [32:0] w4; always_ff @(posedge clk) w4 <= ((33'(w1) | ((33'd829031094 & 33'(a2)) & {a0[26:5], 11'(w0)})) ^ ({a0[32:4], (~4'd0)} >>> w1[9:8]));
  logic [4:0] w5; always_ff @(posedge clk) w5 <= w1[4:0];
  assign ow1 = w1, ow5 = w5;
endmodule
