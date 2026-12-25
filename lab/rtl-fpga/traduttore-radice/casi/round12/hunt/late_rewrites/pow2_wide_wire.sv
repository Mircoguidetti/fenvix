module pow2_wide_wire(input clk, input [6:0] s, output [99:0] q);
  wire [99:0] two = 100'd2;
  assign q = two ** s;
endmodule
