module t(input clk, input rst, input [3:0] x, output logic [3:0] y);
logic ar; always_comb ar = rst;
always_ff @(posedge clk or posedge ar) if (ar) y <= 3; else y <= y + x;
endmodule
