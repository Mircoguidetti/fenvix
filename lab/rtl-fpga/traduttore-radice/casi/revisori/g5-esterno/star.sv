module sub #(parameter P=5)(input clk, input en, input [3:0] d, output reg [3:0] y, output reg [3:0] r, output reg [3:0] z);
 reg [3:0] k, u;
 wire [3:0] w = P;
 always @(*) y = P;
 always @(*) k = ~w;
 always @* begin z = 4'd2; if (P==5) z = 4'd9; end
 always @(*) u = 4'd6;
 always @(posedge clk) if (en) r <= k ^ d ^ u;
endmodule
module q(input clk, input en, input [3:0] d, output [3:0] y, r, z);
 sub s(.*);
endmodule
