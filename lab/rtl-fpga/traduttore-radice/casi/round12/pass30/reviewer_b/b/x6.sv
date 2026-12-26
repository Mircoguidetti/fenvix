// t - clk=2
typedef struct packed {logic [7:0] a; logic [4:0] b; logic [15:0] c; logic [2:0] e;} s_t; module t(input clk, input [2:0] i, input d, output s_t s); always_ff @(posedge clk) s.b[i]<=d; endmodule
