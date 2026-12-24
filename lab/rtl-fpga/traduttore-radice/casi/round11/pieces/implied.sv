module implied(input clk, input a, input b, input [7:0] d, output reg x, output y, output z);
  assign y = (a -> b); assign z = (a <-> d[0]); always @(posedge clk) if (((d[1] || a) -> (b && d[2]))) x <= d[3];
endmodule
