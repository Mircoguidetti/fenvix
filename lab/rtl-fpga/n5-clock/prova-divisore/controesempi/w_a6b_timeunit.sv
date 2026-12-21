module q(input clk, input c, output reg [3:0] o);
  timeunit 1ns; timeprecision 1ps;
  always @(posedge clk) if (c) o <= o + 4'd1;
endmodule
