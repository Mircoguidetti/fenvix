module q #(parameter P=1)(input clk, input we, input [7:0] a, output [7:0] o, output reg [7:0] z);
  reg [7:0] h = 8'hA5; initial h[3:0] = 4'd9;
  always @(posedge clk) begin if (we) h <= a; z <= a; end
  assign o = h;
endmodule
