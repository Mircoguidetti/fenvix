module q(input clk, input rst, input we, input a, input ra, input [7:0] d, output [7:0] o);
  reg [7:0] m [0:1];
  always @(posedge clk) if (rst) begin m[0] <= 5; m[1] <= 6; end else if (we) m[a] <= d;
  assign o = m[ra];
endmodule
