module q(input clk, input we, input [1:0] a, input [1:0] ra, input [7:0] d, output [7:0] o);
  logic [7:0] m [0:3]; initial m = '{8'd1,8'd2,8'd3,8'd4};
  always @(posedge clk) if (we) m[a] <= d;
  assign o = m[ra];
endmodule
