module t(input clk, input [3:0] a, output logic h); typedef struct packed {logic [3:0] m; logic [3:0] v;} r_t; localparam r_t R = '{m:4'b1??0, v:4'd3};
 assign h = a ==? R.m; endmodule
