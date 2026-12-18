module reg1(input clk, input d, output q);
  reg s = 1'b0;
  always @(posedge clk) s <= d;
  assign q = s;
endmodule
module q(input clk, input a, output y_o, output r_o);
  reg r1 = 1'b0, r2 = 1'b0;
  wire y;
  always @(posedge clk) r1 <= a;
  always @(posedge clk) r2 = r1;
  reg1 u(.clk(clk), .d(r2), .q(y));
  assign y_o = y; assign r_o = r2;
endmodule
