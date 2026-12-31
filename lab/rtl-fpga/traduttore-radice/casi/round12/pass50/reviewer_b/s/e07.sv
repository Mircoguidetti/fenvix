// credits, out-of-order return with a table of structs, unions, tag free list
module e07 #(parameter T=SIZE, TW=$clog2(T))(input logic clk, rst_n, input logic iv, input logic [23:0] iq, output logic ir, output logic ov, output logic [TW-1:0] ot, input logic bv, input logic [TW-1:0] bt, input logic [15:0] bd, output logic rv, output logic [15:0] rd, output logic [7:0] rk, input logic rr);
  typedef union packed { logic [23:0] raw; struct packed { logic [7:0] k; logic [15:0] a; } f; struct packed { logic [3:0] hi; logic [19:0] lo; } g; } q_t; typedef enum logic [1:0] {FREE, WAIT, DONE} st_t; typedef struct packed { st_t st; q_t q; logic [15:0] d; } e_t;
  e_t tb [T]; logic [TW-1:0] h, t; logic [TW:0] n; q_t in; assign in = iq; assign ir = n != T, ov = iv & ir, ot = t, rv = n != 0 && tb[h].st == DONE, rd = tb[h].d ^ 16'(tb[h].q.g.lo), rk = tb[h].q.f.k;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h <= '0; t <= '0; n <= '0; for (int i = 0; i < T; i++) tb[i].st <= FREE; end else begin
    if (ov) begin tb[t].st <= WAIT; tb[t].q <= in; t <= t + 1'b1; end if (bv && tb[bt].st == WAIT) begin tb[bt].st <= DONE; tb[bt].d <= bd; end if (rv && rr) begin tb[h].st <= FREE; h <= h + 1'b1; end n <= n + ov - (rv & rr); end
endmodule
