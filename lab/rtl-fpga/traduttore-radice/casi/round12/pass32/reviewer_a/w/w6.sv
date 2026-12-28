// w6 parameter 0: a block that is switched off
module t #(parameter EN = 0) (input clk, input [2:0] a, b, output reg [7:0] y); wire w = EN ? a[0] : 1'b0; reg [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1; always @(w) y = c; endmodule
