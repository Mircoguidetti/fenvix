module T9(input clk, input [3:0] a, input [2:0] n, output logic [3:0] o, output logic [3:0] m);
  typedef struct packed {logic [1:0] prev; logic [1:0] cur; logic v;} st;
  st r; integer k;
  always_comb begin
    r.v = a[3]; m = 0; for (k = 0; k < n; k = k + 1) m = m + a;
    r.prev = r.cur;
    r.cur = a[1:0];
  end
  assign o = {r.prev, r.cur};
endmodule
