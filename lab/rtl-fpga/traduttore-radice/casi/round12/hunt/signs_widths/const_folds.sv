module const_folds(input clk, input [7:0] a, input [3:0] n, output [7:0] o1, o2, o3, o4, o5, o6, output [2:0] f);
  assign o1 = (a >> 3) >> 6; assign o2 = (a << 3) >> 3; assign o3 = (a >> n) >> n; assign o4 = ((a & 8'hf0) >> 4) | ((a & 8'h0f) << 4);
  assign o5 = {a[3:0], a[7:4]} & 8'h3c; assign o6 = (a % 8) + (a / 4) * 2;
  assign f = {{1'b0, a} > 9'h0ff, {4'b0, a} < 12'h100, 16'(a) == 16'h1ff};
endmodule
