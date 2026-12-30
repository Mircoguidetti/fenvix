// tile glue: package types through 3 levels, parameter arrays, unpacked array ports with slices, wires with inits, functions with ref-free outputs, casez priority, z-free muxes
package tp; parameter int BANKS = 4; typedef logic [31:0] word_t; typedef word_t line_t [BANKS]; typedef struct packed {logic w; logic [5:0] row; logic [1:0] bank; logic [3:0] be; word_t d;} breq_t;
  typedef enum logic [1:0] {RR, PRIO, AGE} arb_e; parameter arb_e ARB [3] = '{RR, PRIO, AGE}; endpackage
module arb import tp::*; #(parameter arb_e K = RR, parameter int N = 3) (input logic clk, rst_n, input logic [N-1:0] rq, input logic [N-1:0][3:0] pri, output logic [N-1:0] gn);
  if (K == RR) begin : a logic [2*N-1:0] dbl, g2; logic [N-1:0] base; assign dbl = {rq, rq}; assign g2 = dbl & ~(dbl - (2*N)'(base)); assign gn = g2[N-1:0] | g2[2*N-1:N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) base <= N'(1); else if (|gn) base <= {gn[N-2:0], gn[N-1]}; end
  else if (K == PRIO) begin : b always_comb begin gn = '0; for (int i = 0; i < N; i++) if (rq[i]) begin gn = '0; gn[i] = 1; end end end
  else begin : c always_comb begin logic [3:0] best; int w; best = '0; w = -1; gn = '0; for (int i = 0; i < N; i++) if (rq[i] && (w < 0 || pri[i] > best)) begin best = pri[i]; w = i; end if (w >= 0) gn[w] = 1'b1; end end
endmodule
module mbank import tp::*; #(parameter int ID = 0) (input logic clk, rst_n, input logic [2:0] rq, input breq_t r [3], input logic [2:0][3:0] pri, output logic [2:0] gn, output word_t q, output logic qv, output logic [1:0] qs);
  arb #(.K(ARB[ID % 3])) u_a (.clk, .rst_n, .rq, .pri, .gn); breq_t s; always_comb begin s = 'x; unique case (1'b1) gn[0]: s = r[0]; gn[1]: s = r[1]; gn[2]: s = r[2]; default: s = '0; endcase end
  word_t mem [64]; always_ff @(posedge clk) if (|gn) begin if (s.w) begin for (int b = 0; b < 4; b++) if (s.be[b]) mem[s.row][b*8+:8] <= s.d[b*8+:8]; end else q <= mem[s.row]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin qv <= 0; qs <= 0; end else begin qv <= |gn & ~s.w; qs <= gn[2] ? 2 : gn[1] ? 1 : 0; end
endmodule
module i1 import tp::*; (input logic clk, rst_n, input logic [2:0] v, input breq_t r [3], input logic [2:0][3:0] pri, output logic [2:0] rdy, output line_t q, output logic [BANKS-1:0] qv, output word_t rs [3], output logic [2:0] rv, output logic [7:0] hist [3]);
  logic [2:0] g [BANKS]; logic [1:0] qs [BANKS];
  for (genvar b = 0; b < BANKS; b++) begin : bk wire [2:0] rq; for (genvar i = 0; i < 3; i++) assign rq[i] = v[i] && r[i].bank == b; mbank #(b) u (.clk, .rst_n, .rq(rq), .r(r), .pri, .gn(g[b]), .q(q[b]), .qv(qv[b]), .qs(qs[b])); end
  always_comb begin rdy = '0; foreach (g[b]) rdy |= g[b]; end
  always_comb begin rv = '0; for (int i = 0; i < 3; i++) begin rs[i] = '0; for (int b = 0; b < BANKS; b++) if (qv[b] && qs[b] == i) begin rs[i] = rs[i] | q[b]; rv[i] = 1'b1; end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) hist <= '{default: '0}; else foreach (hist[i]) if (v[i] & ~rdy[i] && hist[i] != 8'hff) hist[i] <= hist[i] + 8'd1;
endmodule
