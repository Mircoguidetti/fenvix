module q(input clk, input we, input [1:0] a, input [1:0] ra, input [7:0] d, output reg [7:0] o);
  reg [7:0] m [0:3];
  always @(posedge clk) begin if (we) m[a] <= d; else if (d[0]) m[a] <= 8'd3; end
  always @(negedge clk) o <= m[ra];
endmodule
