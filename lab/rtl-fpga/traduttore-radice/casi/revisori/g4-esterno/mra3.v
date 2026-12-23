module q(input clk, input rst_n, input we, input a, input ra, input [7:0] d, output [7:0] o);
  reg [7:0] m [0:1];
  always @(posedge clk or negedge rst_n) if (!rst_n) begin m[0] <= 0; m[1] <= 0; end else if (we) m[a] <= d;
  assign o = m[ra];
endmodule
