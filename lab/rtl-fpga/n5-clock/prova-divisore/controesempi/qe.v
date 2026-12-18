// Revisore esterno del codice, giro 3: fronte nel corpo di un initial (initial forever @(posedge clk) ...).
module q(input clk, input a, output y_o, output r_o);
  reg r1 = 1'b0, r2 = 1'b0, y = 1'b0;
  always @(posedge clk) r1 <= a;
  initial forever @(posedge clk) r2 = r1;
  always @(posedge clk) y <= r2;
  assign y_o = y; assign r_o = r2;
endmodule
