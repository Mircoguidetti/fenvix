module sub #(parameter type T = int, parameter T INIT = '0)(input clk, input T d, output T q); initial q = INIT; always_ff @(posedge clk) q <= d; endmodule
module t06(input clk, input [11:0] a, output [11:0] y); typedef struct packed { logic [3:0] x; logic [7:0] y; } s_t; s_t s; sub #(.T(s_t), .INIT('{x: 4'h9, y: 8'h1})) u(clk, a, s); assign y = s; endmodule
