module q(input clk, input we, input [1:0] ra, input [7:0] d, output [7:0] o);
  reg [7:0] m [0:3];
  always @(posedge clk) begin if (we) m[0] <= d; m[1] <= 8'd7; m[2] <= m[2]; end
  assign o = m[ra];
endmodule
