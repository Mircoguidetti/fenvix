module undriven_wire(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [3:0] w; always @(posedge clk) q <= {w, d};
endmodule

