//# fc
module t(input clk, input [7:0] a, output reg [7:0] o); always @* begin case (a[1:0]) // synopsys full_case parallel_case
2'b00: o = 1; 2'b01: o = 2; endcase end endmodule
