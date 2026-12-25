// `tick` comes from logic and is the clock of another chip
module div(input clk, input en, output tick, output [2:0] left);
  reg [2:0] c = 0;
  always @(posedge clk) if (en) c <= c == 3'd4 ? 3'd0 : c + 3'd1;
  assign tick = c == 3'd4; assign left = 3'd4 - c;
endmodule
