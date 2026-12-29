module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [7:0] p = 3; reg [7:0] r = 8'd4 + 2; always @(posedge clk) begin q <= p + r; p <= a; end assign w=p;
endmodule
