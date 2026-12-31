typedef struct packed { logic v; logic [2:0] st; logic [15:0] d; } e_t;
module tm1 #(parameter P=SIZE)(input logic clk, input logic [P-1:0] we, input logic [P-1:0][4:0] r, input logic [P-1:0][3:0] c, input logic [P-1:0][15:0] d, input logic [P-1:0][1:0] be, output e_t [23:0][11:0] t, output logic [P-1:0][15:0] q, output logic [P-1:0] v);
  always_ff @(posedge clk) for (int p = 0; p < P; p++) begin if (we[p] && r[p] < 24 && c[p] < 12) begin t[r[p]][c[p]].v <= 1; t[r[p]][c[p]].st <= p[2:0]; for (int b = 0; b < 2; b++) if (be[p][b]) t[r[p]][c[p]].d[8*b +: 8] <= d[p][8*b +: 8]; end q[p] <= t[r[p]][c[p]].d; v[p] <= t[r[p]][c[p]].v; end
endmodule
