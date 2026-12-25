module k5(input clk, input [48:0] i, input [7:0] c, input [99:0] big, output [40:0] d, output [89:0] e, output [66:0] f, output [83:0] j, output [13:0] k, output [32:0] l);
 typedef struct packed { logic [27:0] h; logic [2:0][6:0] v; } s_t; s_t q; always_ff @(posedge clk) q <= i;
 typedef struct packed { logic [2:0][32:0] v; } t_t; t_t t; always_ff @(posedge clk) t <= big;
 assign d = q.v[c[1:0] +: 5]; assign e = t.v[c[1:0] +: 2]; assign f = t.v[c[1:0]]; assign j = q.v[c[2:0] +: 12]; assign k = q.v[c[1:0] +: 2]; assign l = t.v[c[1:0]][c[7:2] +: 9];
endmodule
