module top(input clk, input x, input [7:0] d, output reg [7:0] q);
  task t(input x, input [7:0] d, output [7:0] o); reg [7:0] c; begin if (x) c = d; o = c; end endtask
  always @(posedge clk) t(x, d, q);
endmodule
