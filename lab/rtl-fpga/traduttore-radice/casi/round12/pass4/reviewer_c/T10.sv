module T10(input clk, input [3:0] a, input [2:0] n, output logic [3:0] o);
  typedef struct packed {logic [1:0] prev; logic [1:0] cur; logic v;} st;
  st r;
  always_comb begin
    r.v = a[3];
    if (a == 4'hf) $display("full");
    r.prev = r.cur;
    r.cur = a[1:0];
  end
  assign o = {r.prev, r.cur};
endmodule
