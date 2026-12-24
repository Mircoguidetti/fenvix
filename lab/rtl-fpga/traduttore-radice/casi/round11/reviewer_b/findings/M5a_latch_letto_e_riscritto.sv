module sgc(input clk, input [7:0] a, input [7:0] b, output reg [7:0] q); reg [7:0] d, e, t, y; always @(posedge clk) begin d <= a; e <= b; q <= y; end
always @* begin if (d[0]) t = d; y = t ^ 8'h0f; if (e[0]) t = e; end endmodule
