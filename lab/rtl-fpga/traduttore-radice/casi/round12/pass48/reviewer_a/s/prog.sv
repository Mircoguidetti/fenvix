module bind_(input clk, input [31:0] a, output logic [31:0] y); always_ff @(posedge clk) y <= a; endmodule module chk(input clk, input [31:0] y); logic [31:0] z; always_ff @(posedge clk) z <= y; endmodule bind bind_ chk c(.clk, .y);
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
bind_ u(clk, a, y);
endmodule
