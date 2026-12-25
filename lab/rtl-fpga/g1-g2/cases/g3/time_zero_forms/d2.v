module d2(input clk, input v, input [15:0] d, output [71:0] wide);
  reg [71:0] h;
  always @(posedge clk) h <= {h[55:0], d};
  assign wide = h ^ {72{v}};
endmodule
