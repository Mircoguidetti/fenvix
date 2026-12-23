module divide_by_itself(input clk, input i1, input [2:0] x, input [4:0] y, input signed [4:0] z, output reg [2:0] p, output reg [4:0] q, output reg [4:0] r, output reg [4:0] s, output reg signed [4:0] t, output reg [7:0] u, output reg v);
 wire [2:0] w = x; reg [2:0] m; always @(posedge clk) m <= x;
 always @(posedge clk) begin p <= x / w; q <= (x & y) / (x & y); r <= (x + y) / (y + x); s <= i1 / i1; t <= z / z; u <= {x, y} / {w, y}; v <= m / m; end
endmodule
