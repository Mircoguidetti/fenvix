module q #(parameter P=1)(input clk, input we, input [7:0] a, output [7:0] o, output reg [7:0] z);
  reg [7:0] k = 8'd3; reg [7:0] h = k + 1;
  always @(posedge clk) begin if (we) h <= a; k <= h; z <= a; end
  assign o = h;
endmodule
