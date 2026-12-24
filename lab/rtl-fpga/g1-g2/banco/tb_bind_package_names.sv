module bpn_mon(input logic clk, input logic idle, input logic ok, input logic [7:0] lim);
  always @(negedge clk) $display("mon %m idle %b ok %b lim %0d", idle, ok, lim);
endmodule
module bpn_mon2(input logic [7:0] lim, input logic [1:0] run);
  initial #1 $display("mon2 %m lim %0d run %0d", lim, run);
endmodule
module tb;
  logic clk = 0, go = 1; bpn_pkg::state_t st; logic [7:0] cnt;
  bpn dut(.clk(clk), .go(go), .st(st), .cnt(cnt));
  bind bpn bpn_mon u_mon(.clk(clk), .idle(st == IDLE), .ok(cnt <= LIMIT), .lim(LIMIT));
  bind bpn_leaf bpn_mon2 u_mon2(.lim(LIMIT), .run(RUN));
  initial begin
    repeat (8) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_bpn: %s cnt %0d", st.name(), cnt); $finish;
  end
endmodule
