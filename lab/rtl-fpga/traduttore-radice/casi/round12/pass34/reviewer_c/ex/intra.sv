module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(posedge clk) begin q <= #1 a; end assign w=q;
endmodule
