module i #(parameter P = 1)(output [15:0] v); assign v = ~P; endmodule
module t_un4(input clk, input a, output [47:0] o); typedef struct packed {logic [7:0] h, l;} s; localparam s K = 16'h1234; i #(K.h) x(o[15:0]); i #(K[7:4]) y(o[31:16]); i #(8'(5)) z(o[47:32]); endmodule
