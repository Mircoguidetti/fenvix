module t(input clk, input signed [64:0] a65,b65, input signed [96:0] a97,b97, input signed [32:0] a33,b33, input signed [128:0] a129,b129,
 output signed [64:0] e65, output signed [96:0] e97, output signed [32:0] e33, output signed [128:0] e129);
 assign e65=(a65+b65)>>>130; assign e97=(a97+b97)>>>130; assign e33=(a33+b33)>>>64; assign e129=(a129+b129)>>>200;
endmodule
