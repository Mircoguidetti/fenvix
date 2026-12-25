module t(input clk, input [3:0] d, output logic [3:0] q, output logic div, output logic [3:0] dr);
  initial div = 0;
  always @(posedge clk) div = ~div;    // clock divided by 2, written with = as the books say
  always @(posedge clk) dr <= d;
  always @(posedge div) q <= dr;
endmodule
