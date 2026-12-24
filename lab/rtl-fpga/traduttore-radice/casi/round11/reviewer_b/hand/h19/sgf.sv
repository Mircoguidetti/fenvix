module sgf(input clk, input en, input [7:0] a, output reg [7:0] p, output reg [7:0] o); reg [7:0] d; always @(posedge clk) if (en) d <= a;
always @* begin o = p; p = d; end endmodule
