// @ ifreg2 - clk=2
module ifreg2(input clk, input [7:0] d, output logic [7:0] o);
  logic [7:0] cnt; logic div = 0; logic [7:0] a;
  always @(posedge clk) div = ~div;
  always @(posedge clk) a <= d;
  always @(posedge div) cnt <= a;
  assign o = a;
endmodule
