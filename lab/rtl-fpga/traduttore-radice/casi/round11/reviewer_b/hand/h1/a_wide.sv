//C clk=2
module a_wide(input clk, input [199:0] a, input [130:0] b, input [8:0] s, output reg [199:0] x, output reg [330:0] y, output reg z, output reg [65:0] w);
 always @(posedge clk) begin x <= (a + b) >>> s; y <= a * b; z <= $signed(a) < $signed(b); w <= a[s +: 66] - b[s[6:0] +: 64]; end
endmodule
