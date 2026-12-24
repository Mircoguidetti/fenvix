module sgb(input clk, input [7:0] a, input [7:0] b, output reg [7:0] y, output reg [7:0] z); reg [7:0] d, e, t; always @(posedge clk) begin d <= a; e <= b; end
always @* begin if (d[0]) t = d; y = t ^ 8'h0f; if (e[0]) t = e; z = t; end endmodule
