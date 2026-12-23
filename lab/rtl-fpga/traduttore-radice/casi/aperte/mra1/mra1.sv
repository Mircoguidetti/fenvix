module q(input clk, input rst_n, input we, input [1:0] a, input [1:0] ra, input [7:0] d, output [7:0] o);
  logic [7:0] m [0:3];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) m <= '{default:'0}; else if (we) m[a] <= d;
  assign o = m[ra];
endmodule
