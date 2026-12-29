module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(posedge clk) begin : bl automatic int x = q; x = x + a; q <= x; end assign w=q;
endmodule
