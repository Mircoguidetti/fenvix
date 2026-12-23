module q(input clk, input rst, input v, input [7:0] x, output reg [7:0] y, output reg e);
parameter EN = 0;
reg drop = 1'b0;
always @(posedge clk) begin y <= x; e <= v & ~drop; if (rst) begin e <= 0; drop <= 0; end else if (EN && !v) drop <= 1'b1; end
endmodule
