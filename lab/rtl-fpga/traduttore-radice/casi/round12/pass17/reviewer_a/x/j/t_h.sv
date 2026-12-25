module t_h(input clk, input [3:0] a, output logic [1:0] o); typedef struct packed {logic [1:0] h, l;} s; localparam s P = '{h: 2'b1x, l: 0}; always_comb o = a == P ? 1 : 2; endmodule
