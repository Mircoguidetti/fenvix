// 256 counters and timers in structs, two events that touch any of them, a walk that ages one each clock, a sum by a generate tree
module L3 #(parameter N = 256) (input logic clk, rst_n, input logic v, w, input logic [7:0] a, b, input logic [11:0] d, output logic [11:0] q, output logic e, output logic [19:0] s); typedef struct packed {logic on; logic [2:0] age; logic [11:0] c;} e_t; e_t t [N]; logic [7:0] k;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (t[i]) t[i] <= '0; k <= '0; e <= 0; end else begin k <= k + 1; e <= 0; if (t[k].on) begin if (&t[k].age) begin t[k].on <= 0; e <= 1; end else t[k].age <= t[k].age + 1; end if (v) begin t[a].c <= t[a].c + d; t[a].age <= '0; t[a].on <= 1; end if (w) t[b] <= '{on: v && a == b, default: '0}; end assign q = t[b].c;
  logic [19:0] n [2*N]; for (genvar i = 0; i < N; i++) assign n[N+i] = 20'(t[i].c); for (genvar i = 1; i < N; i++) assign n[i] = n[2*i] + n[2*i+1]; always_ff @(posedge clk) s <= n[1];
endmodule
