module e4(input clk, rst_n, input [7:0] a, input [2:0] i, input we, output logic [31:0] y, output logic [7:0] z, output logic [15:0] c);
 typedef struct packed {logic v; logic [2:0] id; logic [7:0] d;} ent_t; ent_t [7:0] q; logic [2:0] h, t; ent_t n;
 always_comb begin n = q[h]; if (n.v && n.id == i) n.d ^= a; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (q[k]) q[k].v <= 0; h <= 0; t <= 0; end
  else begin if (we && !q[t].v) begin q[t] <= '{v:1, id:i, d:a}; t <= t+1; end foreach (q[k]) if (q[k].v && q[k].id == i && a[k]) q[k].d <= q[k].d + 8'(k); if (n.v && a[7]) begin q[h].v <= 0; h <= h + 1; end end
 assign y = {20'(n), 4'(t-h), 8'(q[a[2:0]].d)}; assign z = q[i].d; always_ff @(posedge clk) c <= 16'(n) - c;
endmodule
