module k1(input clk, input [48:0] i, input [7:0] c, output logic a, b);
 typedef struct packed { logic [27:0] h; logic [2:0][6:0] v; } s_t; s_t q; always_ff @(posedge clk) q <= i;
 assign a = c[4:3] >= q.v[16:5]; assign b = |q.v[16:5];
endmodule
