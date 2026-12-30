module b08(input clk, input [7:0] x, output reg [7:0] y1, y2, y3); // order of always with blocking pipeline (race) classic
 reg [7:0] s; always @(posedge clk) s = x; always @(posedge clk) y1 = s; always @(posedge clk) begin y2 <= y1; y3 = y2; end endmodule
