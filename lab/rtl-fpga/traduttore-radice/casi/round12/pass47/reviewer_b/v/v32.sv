// watchdog and soft reset from a register, clock enable tree, counters with different wrap, pwm
module v32(input logic clk, por_n, kick, wr, input logic [2:0] a, input logic [15:0] d, output logic pwm, wd, output logic [15:0] cnt, output logic [3:0] dig [3], output logic tick);
  logic srst, rn; logic [15:0] top, cmp; logic [5:0] w; assign rn = por_n & ~srst;
  always_ff @(posedge clk or negedge por_n) if (!por_n) begin srst <= 0; w <= 0; end else begin srst <= (wr && a == 7 && d[0]) || w == 6'd45; if (kick | srst) w <= 0; else w <= w + 1'b1; end assign wd = srst;
  always_ff @(posedge clk or negedge rn) if (!rn) begin top <= 16'd999; cmp <= 16'd500; end else if (wr) case (a) 0: top <= d; 1: cmp <= d; default: ; endcase
  always_ff @(posedge clk or negedge rn) if (!rn) cnt <= 0; else if (cnt >= top) cnt <= 0; else cnt <= cnt + 1; assign pwm = cnt < cmp, tick = cnt == top;
  always_ff @(posedge clk or negedge rn) if (!rn) dig <= '{3{4'd0}}; else if (tick) begin automatic logic c = 1; for (int i=0;i<3;i++) if (c) begin if (dig[i] == 9) dig[i] <= 0; else begin dig[i] <= dig[i] + 1; c = 0; end end end
endmodule
