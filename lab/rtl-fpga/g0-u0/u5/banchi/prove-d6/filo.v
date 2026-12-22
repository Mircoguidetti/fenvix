module filo(input clk, input rst_b, input d, output reg q);
  wire c2;
  assign c2 = clk;
  always @(posedge c2 or negedge rst_b) if (!rst_b) q <= 0; else q <= d;
endmodule
