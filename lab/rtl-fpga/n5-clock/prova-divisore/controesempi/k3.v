// registro con reset asincrono che tiene se stesso: circt-verilog lo piega nella costante di reset
module q(input clk, input a, output y_o, output r_o);
  reg [1:0] q3; reg y = 1'b0;
  always @(posedge clk or posedge a) if (a) q3 <= 2'b11; else q3 <= q3;
  always @(posedge clk) y <= q3[1];
  assign y_o = y; assign r_o = q3[0];
endmodule
