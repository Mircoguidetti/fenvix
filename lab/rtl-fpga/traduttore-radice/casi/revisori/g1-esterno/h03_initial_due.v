module q #(parameter P=1)(input clk, input we, input [7:0] a, output [7:0] o, output reg [7:0] z);
  reg [7:0] h; initial begin h = 8'd3; h = 8'd5; end
  always @(posedge clk) begin if (we) h <= a; z <= a; end
  assign o = h;
endmodule
