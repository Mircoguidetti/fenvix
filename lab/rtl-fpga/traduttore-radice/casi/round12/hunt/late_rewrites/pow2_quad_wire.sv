module pow2_quad_wire(input clk, input [5:0] s, output [49:0] q);
  wire [49:0] two = 50'd2;
  assign q = two ** s;
endmodule
