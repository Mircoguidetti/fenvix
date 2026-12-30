module e3(input clk, input [2:0] h, ae, input en, input [63:0] d, output logic [63:0] o, output logic [2:0] p);
 typedef struct packed {logic [63:0] d; logic v; logic [2:0] nxt;} e_t; e_t q [8], n [8];
 always_comb begin n = q; if (en) n[n[h].nxt] = '{d: d, v: 1, nxt: ae}; end
 always_ff @(posedge clk) q <= n; assign o = q[ae].d; assign p = q[ae].nxt;
endmodule
