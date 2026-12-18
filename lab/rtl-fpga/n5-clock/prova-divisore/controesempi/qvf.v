module q(input clk, input a, output y_o, output r_o);
  reg r1 = 1'b0, r2 = 1'b0, y = 1'b0;
  function automatic void scrivi(); r2 = r1; endfunction
  always @(posedge clk) r1 <= a;
  always @(posedge clk) scrivi();
  always @(posedge clk) y <= r2;
  assign y_o = y; assign r_o = r2;
endmodule
