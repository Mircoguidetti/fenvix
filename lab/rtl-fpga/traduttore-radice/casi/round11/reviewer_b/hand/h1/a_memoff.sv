//C clk=2
module a_memoff(input clk, input we, input [4:0] wa, input [4:0] ra, input [7:0] d, output [7:0] q, output reg [7:0] qr);
 reg [7:0] m [5:20]; always @(posedge clk) begin if (we) m[wa] <= d; qr <= m[ra]; end assign q = m[ra];
endmodule
