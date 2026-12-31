// tile power controller: FSM with async inputs, isolation, retention by level latches, counters with terminal by parameter, reset sequencer, `priority if`, wires with `tri0`-less pulls, for tiles in generate, one hot checks
module e06 #(parameter int T = 4) (input logic clk, por_n, input logic [T-1:0] rq, idle, input logic [T-1:0][15:0] st, output logic [T-1:0] iso, sw, crst_n, cken, ack, output logic [T-1:0][15:0] kept, output logic [$clog2(T+1)-1:0] on);
  typedef enum logic [5:0] {OFF = 6'b000001, RAMP = 6'b000010, RST = 6'b000100, RUN = 6'b001000, DRAIN = 6'b010000, SAVE = 6'b100000} s_e;
  logic [T-1:0] ramp; logic [T-1:0] sel;
  for (genvar t = 0; t < T; t++) begin : g
    s_e s, n; logic [3:0] c; logic [1:0] rs; logic load, sv;
    always_ff @(posedge clk or negedge por_n) if (!por_n) rs <= '0; else rs <= {rs[0], rq[t]};
    always_comb begin n = s; load = 0; priority case (1'b1) s[0]: if (rs[1] && sel[t]) begin n = RAMP; load = 1; end s[1]: if (c == 0) begin n = RST; load = 1; end s[2]: if (c[3:2] == 2'b01) n = RUN; s[3]: if (!rs[1]) n = DRAIN; s[4]: if (rs[1]) n = RUN; else if (idle[t]) n = SAVE; s[5]: n = OFF; endcase end
    always_ff @(posedge clk or negedge por_n) if (!por_n) begin s <= OFF; c <= '0; end else begin s <= n; if (load) c <= 4'(5 + 3 * t); else if (c != 0) c <= c - 1'b1; end
    assign ramp[t] = s == RAMP; assign iso[t] = !(s inside {RUN, DRAIN}); assign sw[t] = s != OFF; assign ack[t] = s == RUN; assign cken[t] = s[3] | s[4] | s[2];
    always_ff @(negedge clk or negedge por_n) if (!por_n) crst_n[t] <= 0; else crst_n[t] <= s[3] | s[4] | s[5];
    assign sv = s[5] & ~clk; always_latch if (!por_n) kept[t] = 16'h0; else if (sv) kept[t] = st[t];
  end
  assign sel = (|ramp) ? '0 : rq & -rq & ~sw; assign on = $clog2(T+1)'($countones(sw));
endmodule
