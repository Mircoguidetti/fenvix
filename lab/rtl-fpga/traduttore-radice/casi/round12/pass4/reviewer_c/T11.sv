// the same with always_comb and a struct; the latch keeps dfg away
module T11(input clk, input [1:0] cur, input en, input mode, output logic [1:0] prev_o, output logic [1:0] cur_o, output logic hit);
  typedef struct packed {logic [1:0] prev; logic [1:0] cur; logic en;} st;
  st r;
  always @* begin
    r.en = en;
    r.prev = r.cur;
    r.cur = cur;
    if (mode) hit = r.prev[0];
  end
  assign prev_o = r.prev; assign cur_o = r.cur;
endmodule
