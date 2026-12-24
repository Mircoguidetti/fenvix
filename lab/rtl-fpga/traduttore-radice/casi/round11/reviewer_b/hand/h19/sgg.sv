module sgg(input clk, input en, input [7:0] a, output reg [7:0] o); reg [7:0] d, p; always @(posedge clk) if (en) d <= a;
always @(d) begin o = p; p = d; end endmodule
