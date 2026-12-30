module e4(input clk, input [2:0] h, ae, input en, input [63:0] d, output logic [63:0] o, output logic [2:0] p);
 typedef struct packed {logic [63:0] d; logic v; logic [2:0] nxt;} e_t; e_t q [8];
 always_ff @(posedge clk) begin if (en) q[q[h].nxt] = '{d: d, v: 1, nxt: ae}; o <= q[ae].d; p <= q[ae].nxt; end
endmodule
