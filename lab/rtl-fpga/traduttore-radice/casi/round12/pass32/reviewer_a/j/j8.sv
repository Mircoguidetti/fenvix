// j8 pointers with a difference
module t(input clk, input [10:0] w, input [10:0] r, output reg almost); wire [10:0] used = w - r; always_ff @(posedge clk) almost <= used >= 11'd1020; endmodule
