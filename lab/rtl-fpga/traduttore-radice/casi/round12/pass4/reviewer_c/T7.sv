// struct: a field read before it is written in this run
module T7(input clk, input [3:0] a, input [1:0] i, output logic [3:0] o, output logic [3:0] m);
  typedef struct packed {logic [1:0] prev; logic [1:0] cur; logic v;} st;
  st r;
  always_comb begin
    r.v = a[3]; m = 0; m[i] = a[0];
    r.prev = r.cur;
    r.cur = a[1:0];
  end
  assign o = {r.prev, r.cur};
endmodule
