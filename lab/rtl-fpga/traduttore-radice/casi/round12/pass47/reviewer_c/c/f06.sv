// two clocks: async fifo gray, toggle sync, divided clock, neg edge capture (DDR), reset sync
module sync #(parameter int W = 1) (input logic c, r_n, input logic [W-1:0] d, output logic [W-1:0] q); logic [W-1:0] m; always_ff @(posedge c or negedge r_n) if (!r_n) {q, m} <= '0; else {q, m} <= {m, d}; endmodule
module f06 #(parameter int A = 4, W = 72) (input logic wc, rc, rst_n, wv, rr, input logic [W-1:0] wd, output logic wr, rv, output logic [W-1:0] rd, output logic [7:0] ddr, input logic [3:0] dq);
  logic [W-1:0] m [1 << A]; logic [A:0] wb, rb, wg, rg, wg2, rg2; logic wrn, rrn; logic [3:0] lo, hi;
  function automatic logic [A:0] b2g(input logic [A:0] b); return b ^ (b >> 1); endfunction
  sync u0 (.c(wc), .r_n(rst_n), .d(1'b1), .q(wrn)); sync u1 (.c(rc), .r_n(rst_n), .d(1'b1), .q(rrn)); sync #(A+1) u2 (.c(wc), .r_n(wrn), .d(rg), .q(rg2)); sync #(A+1) u3 (.c(rc), .r_n(rrn), .d(wg), .q(wg2));
  assign wr = wg != {~rg2[A:A-1], rg2[A-2:0]}; assign rv = rg != wg2; assign rd = m[rb[A-1:0]];
  always_ff @(posedge wc or negedge wrn) if (!wrn) {wb, wg} <= '0; else if (wv && wr) begin wb <= wb + 1; wg <= b2g(wb + 1'b1); end
  always_ff @(posedge wc) if (wv && wr) m[wb[A-1:0]] <= wd;
  always_ff @(posedge rc or negedge rrn) if (!rrn) {rb, rg} <= '0; else if (rr && rv) begin rb <= rb + 1; rg <= b2g(rb + 1'b1); end
  always_ff @(negedge rc) lo <= dq; always_ff @(posedge rc) begin hi <= dq; ddr <= {hi, lo}; end
endmodule
