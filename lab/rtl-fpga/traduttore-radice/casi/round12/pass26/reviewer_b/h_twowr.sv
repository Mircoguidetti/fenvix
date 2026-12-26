//C clk=2
module twowr(input clk, input we1, we2, input [2:0] a1, a2, input [7:0] d1, d2, input [2:0] ra, output [7:0] q, output reg [7:0] rq, output reg [7:0] v);
  reg [7:0] m [0:7];
  always @(posedge clk) begin if (we1) m[a1] <= d1; if (we2) m[a2] <= d2; rq <= m[ra]; end
  assign q = m[ra]; 
  always @(posedge clk) begin v[a1] <= we1; v[a2] <= we2; if (we1 & we2) v[7:4] <= d1[3:0]; end
endmodule
