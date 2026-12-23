module q(input clk, input we, input [3:0] a, input i, output [3:0] o, output reg [3:0] z);
  logic [3:0] m [0:1];
  always @(posedge clk) begin if (we) m <= '{4'd6, 4'd3}; z <= a; end
  assign o = m[i];
endmodule
