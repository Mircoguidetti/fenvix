module n11 (input clk, input en, input [7:0] d, output reg [7:0] q); supply0 vss;
  assign bus = 1'b0; wire [7:0] b = en ? d : {8{vss}};
  always @(posedge clk) q <= b;
endmodule
