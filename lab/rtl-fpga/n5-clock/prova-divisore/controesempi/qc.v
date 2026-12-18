module q(input clk, input a, output y_o, output r_o);
  reg r1 = 1'b0, r2 = 1'b0, y = 1'b0;
  reg t;
  always @(posedge clk) r1 <= a;
  always @(posedge clk) r2 = r1;
  always @* t = r2;
  always @(posedge clk) y <= t;
  assign y_o = y; assign r_o = r2;
endmodule
