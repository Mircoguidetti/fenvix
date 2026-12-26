//# fc2n
module t(input clk, input [7:0] a, output reg [7:0] o); always @* begin o = 9; case (1'b1) a[0]: o = 1; a[1]: o = 2; endcase end endmodule
