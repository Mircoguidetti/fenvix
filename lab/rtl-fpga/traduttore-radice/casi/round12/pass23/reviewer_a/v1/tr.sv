//# tr
module t(input clk, input [7:0] a, output reg [7:0] o); always @(posedge clk) begin o <= a;
// synopsys translate_off
if (a[0]) o <= 8'h55;
// synopsys translate_on
end endmodule
