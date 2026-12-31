// ping-pong buffer, wide write, narrow read, registered output with enable, macros
`define FF(q, d, r) always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= r; else q <= d;
module sram #(parameter D=16, W=32, parameter BE=W/8)(input logic clk, ce, we, input logic [$clog2(D)-1:0] a, input logic [W-1:0] d, input logic [BE-1:0] be, output logic [W-1:0] q);
  logic [W-1:0] m [0:D-1]; always_ff @(posedge clk) if (ce) begin if (we) begin for (int b = 0; b < BE; b++) if (be[b]) m[a][b*8 +: 8] <= d[b*8 +: 8]; end else q <= m[a]; end endmodule
module e04(input logic clk, rst_n, input logic wv, input logic [63:0] wd, input logic [7:0] wb, input logic wl, output logic wr, input logic rq, output logic rv, output logic [15:0] rd, output logic rl);
  logic [1:0] full, full_n, ce; logic ws, rs, rs1; logic [3:0] wa; logic [5:0] ra; logic [1:0] lane; logic [1:0][63:0] q; logic [1:0][3:0] len; logic rgo;
  assign wr = ~full[ws], rgo = rq & full[rs]; wire we = wv & wr; wire wdone = we & (wl | &wa); wire rlast = rgo & (ra == {len[rs], 2'b11});
  always_comb begin full_n = full; if (wdone) full_n[ws] = 1'b1; if (rlast) full_n[rs] = 1'b0; end
  `FF(full, full_n, '0) `FF(ws, ws ^ wdone, 1'b0) `FF(rs, rs ^ rlast, 1'b0) `FF(wa, wdone ? 4'd0 : wa + 4'(we), '0) `FF(ra, rlast ? 6'd0 : ra + 6'(rgo), '0) `FF({rv, rl, lane, rs1}, {rgo, rlast, ra[1:0], rs}, '0)
  always_ff @(posedge clk) if (wdone) len[ws] <= wa;
  for (genvar i = 0; i < 2; i++) begin : b wire w = we && ws == i, r = rgo && rs == i; sram #(.D(16), .W(64)) u(.clk, .ce(w | r), .we(w), .a(w ? wa : ra[5:2]), .d(wd), .be(wb), .q(q[i])); end
  assign rd = q[rs1][lane*16 +: 16];
endmodule
