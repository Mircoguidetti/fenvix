module am1(input clk, input a, output reg r);
  reg t, z;
  always @(*) begin t = 1'b1; z = t; end
  always @(posedge clk) r <= z ^ a;
endmodule
