module ag7_sync(input clk, input rst, input en, input clr, input [7:0] a, output reg [7:0] q, output reg [7:0] p);
  reg [7:0] t;
  always @(posedge clk) begin t = a + 8'd3; if (en) q <= t; if (clr) q <= 0; p <= t; end
endmodule
