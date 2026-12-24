//C clk=2
module b_fnout(input clk, input [7:0] a, input [7:0] b, output reg [7:0] s, output reg c, output reg [7:0] m); function automatic logic add(input [7:0] x, y, output [7:0] z); logic t; {t, z} = x + y; return t; endfunction task automatic mm(input [7:0] x, y, inout [7:0] z); if (x > z) z = x; if (y > z) z = y; endtask
 reg [7:0] tmp; always @(posedge clk) begin c <= add(a, b, tmp); s <= tmp; tmp = 8'd100; mm(a, b, tmp); m <= tmp; end endmodule
