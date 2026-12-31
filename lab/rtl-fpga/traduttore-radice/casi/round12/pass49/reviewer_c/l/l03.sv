//C l03 aclk=2,bclk=6@1
// two async domains, pulses, multi-bit bus with toggle, fifo one-hot pointers, reset synchroniser from a register, watch dog
module rsync(input clk, rst_n, output logic q); logic m; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {q, m} <= '0; else {q, m} <= {m, 1'b1}; endmodule
module l03(input aclk, bclk, rst_n, input push, input [15:0] d, output logic full, output logic ov, output logic [15:0] o, input pop, output logic [2:0] wd, output logic brst);
  logic ar, br; rsync y0(aclk, rst_n, ar); rsync y1(bclk, ar, br); assign brst = br;
  logic [3:0] w1, r1; logic [3:0][15:0] m; logic [1:0][3:0] ws, rs; logic wt, rt; logic [1:0] wts, rts;
  always_ff @(posedge aclk or negedge ar) if (!ar) begin w1 <= 4'b1; wt <= 0; rs <= '{default: 4'b1}; rts <= 0; end else begin rs <= {rs[0], r1}; rts <= {rts[0], rt}; if (push & ~full) begin w1 <= {w1[2:0], w1[3]}; wt <= wt ^ w1[3]; for (int i = 0; i < 4; i++) if (w1[i]) m[i] <= d; end end
  assign full = (w1 == rs[1]) && wt != rts[1];
  always_ff @(posedge bclk or negedge br) if (!br) begin r1 <= 4'b1; rt <= 0; ws <= '{default: 4'b1}; wts <= 0; ov <= 0; o <= '0; end else begin ws <= {ws[0], w1}; wts <= {wts[0], wt}; ov <= 0; if (pop && !(r1 == ws[1] && rt == wts[1])) begin ov <= 1; o <= '0; for (int i = 0; i < 4; i++) if (r1[i]) o <= m[i]; r1 <= {r1[2:0], r1[3]}; rt <= rt ^ r1[3]; end end
  logic [2:0] c; wire to = &c; always_ff @(posedge aclk or negedge br) if (!br) c <= 0; else if (ov) c <= 0; else if (!to) c <= c + 1; always_ff @(posedge to or negedge rst_n) if (!rst_n) wd <= 0; else wd <= wd + 1;
endmodule
