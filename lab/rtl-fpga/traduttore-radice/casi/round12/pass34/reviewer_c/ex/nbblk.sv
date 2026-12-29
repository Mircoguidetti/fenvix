module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [7:0] r; always @(posedge clk) begin r = a; q <= r; r = b; q[7:4] <= r; end assign w=r;
endmodule
