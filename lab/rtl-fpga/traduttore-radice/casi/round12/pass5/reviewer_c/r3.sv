module r3(input clk, input rst, input [7:0] a, output logic [7:0] y, output logic [2:0] st);
  // two-process FSM with a struct, next state filled field by field from the current one
  typedef struct packed { logic [2:0] st; logic [7:0] cnt; logic busy; } reg_t;
  reg_t r, n;
  always_comb begin
    n.st = r.st; n.cnt = r.cnt; n.busy = 0;
    case (r.st) 0: if (a[0]) n.st = 1; 1: begin n.cnt = n.cnt + 1; n.busy = 1; if (n.cnt[2:0] == a[3:1]) n.st = 2; end default: n.st = 0; endcase
  end
  always_ff @(posedge clk) if (rst) r <= '0; else r <= n;
  assign y = r.cnt ^ {8{n.busy}}, st = r.st;
endmodule
