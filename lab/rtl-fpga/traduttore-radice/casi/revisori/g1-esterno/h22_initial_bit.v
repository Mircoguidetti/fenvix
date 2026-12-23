module q #(parameter P=1)(input clk, input we, input [7:0] a, output [7:0] o, output reg [7:0] z);
  reg h; initial h = 1'b1;
  always @(posedge clk) begin if (we) h <= 1'b0; z <= a; end
  assign o = h;
endmodule
