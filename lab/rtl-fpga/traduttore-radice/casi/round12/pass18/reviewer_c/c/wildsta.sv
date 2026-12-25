module t(input clk, input [3:0] a, output logic [1:0] h); typedef struct packed {logic [3:0] m; logic [3:0] v;} r_t; localparam r_t [1:0] R = '{'{m:4'b1??0, v:4'd3}, '{m:4'b0?1?, v:4'd4}};
 always_comb for (int i=0;i<2;i++) h[i] = a ==? R[i].m; endmodule
