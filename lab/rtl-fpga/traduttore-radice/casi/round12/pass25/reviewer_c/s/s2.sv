module top(input clk, output reg [7:0] q);
  task t; reg [7:0] c; begin c = c + 1; q <= c; end endtask
  always @(posedge clk) t;
endmodule
