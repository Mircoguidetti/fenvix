module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
integer i; always @(posedge clk) begin i = 0; while (i < 4 && !a[i]) i = i + 1; q <= i; end assign w=q;
endmodule
