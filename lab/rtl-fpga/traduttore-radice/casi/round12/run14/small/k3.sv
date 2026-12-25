module k3(input clk, input [48:0] i, input [7:0] c, input [48:0] u, output logic a);
 typedef struct packed { logic [27:0] h; logic [2:0][6:0] v; } s_t; s_t q; always_ff @(posedge clk) q <= i;
 assign a = ((c[4:3] >= q.v[16:5]) ? i[5] : u) <= 31'(q.v[2]);
endmodule
