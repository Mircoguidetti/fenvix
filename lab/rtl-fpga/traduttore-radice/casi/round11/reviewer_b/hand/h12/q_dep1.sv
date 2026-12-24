//C clk=2
module q_dep1(input clk, input we, input [0:0] a, input [7:0] d, output [7:0] q, output reg [7:0] r); reg [7:0] m [0:0]; always @(posedge clk) begin if (we) m[a] <= d; r <= m[a]; end assign q = m[0]; endmodule
