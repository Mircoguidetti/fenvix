module q(input clk, input we, input we2, input [1:0] a, input [1:0] a2, input [1:0] ra, input [7:0] d, output [7:0] o);
  reg [7:0] m [0:3];
  always @(posedge clk) begin if (we) m[a] <= d; if (we2) m[a2] <= ~d; end
  assign o = m[ra];
endmodule
