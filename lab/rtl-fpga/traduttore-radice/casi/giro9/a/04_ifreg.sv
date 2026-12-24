// @ ifreg - clk=2
interface bus(input logic clk); logic [7:0] cnt; logic div = 0; logic [7:0] a; endinterface
module ifreg(input clk, input [7:0] d, output logic [7:0] o);
  bus b(clk);
  always @(posedge clk) b.div = ~b.div;
  always @(posedge clk) b.a <= d;
  always @(posedge b.div) b.cnt <= b.a;
  assign o = b.a;
endmodule
