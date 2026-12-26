module duty(input clk, input [7:0] num, den, input [7:0] cnt, output reg pwm);
  always_ff @(posedge clk) if (den / den == cnt[0]) pwm <= 1; else pwm <= 0;
endmodule
module t(input clk, input [7:0] num, cnt, output pwm);
  duty u(clk, num, 8'd0, cnt, pwm);
endmodule
