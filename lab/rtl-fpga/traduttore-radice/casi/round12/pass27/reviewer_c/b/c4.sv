module top(input clk, input clk2, input [3:0] a, input rst, output logic [3:0] y);
 always_ff @(posedge clk iff clk2 or negedge rst) if (!rst) y <= 0; else y <= y + a;
endmodule
