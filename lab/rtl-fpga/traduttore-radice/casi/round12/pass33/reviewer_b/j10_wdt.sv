// quarter-wave table given as a case, as tools write it; comparator for a sigma/PWM output, 14 bit
module sine(input [8:0] p, output reg [13:0] s); integer k; reg [13:0] t [0:511]; initial for (k = 0; k < 512; k = k + 1) t[k] = (k * (1023 - k)) >> 4; always @* s = t[p]; endmodule
module t(input clk, input [8:0] ph, input [13:0] saw, output reg pwm, output reg [13:0] amp); wire [13:0] s; sine u(ph, s); always @(posedge clk) begin amp <= s; pwm <= s >= saw; end endmodule
