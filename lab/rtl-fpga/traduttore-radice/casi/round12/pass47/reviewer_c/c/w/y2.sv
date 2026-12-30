// interface with functions and arrays of structs inside, memory in the interface, clocking of a pipeline by enum state; tasks that write module registers
interface mem_if #(parameter int D = 32, W = 24) (input logic clk); logic [W-1:0] m [D]; logic we; logic [$clog2(D)-1:0] wa, ra; logic [W-1:0] wd; logic [W-1:0] rq; always_ff @(posedge clk) begin if (we) m[wa] <= wd; rq <= m[ra]; end modport u (output we, wa, wd, ra, input rq); endinterface
module y2 (input logic clk, rst_n, go, input logic [4:0] base, len, stride, input logic [23:0] x, output logic [31:0] acc, output logic done, output logic [4:0] dbg, input logic wr, input logic [4:0] wa);
  mem_if #(32, 24) b [2] (.clk); typedef enum logic [2:0] {I, A, R, W0, D} s_t; s_t s; logic [4:0] p, k; logic bk; logic [1:0] pv, pb; logic [23:0] rq [2];
  for (genvar i = 0; i < 2; i++) begin assign b[i].we = wr && wa[0] == i[0]; assign b[i].wa = wa; assign b[i].wd = x; assign b[i].ra = p; assign rq[i] = b[i].rq; end
  task automatic adv(input logic [4:0] st); p <= p + st; k <= k - 1; bk <= ~bk; endtask
  task clr; begin acc <= '0; pv <= '0; pb <= '0; end endtask
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= I; p <= 0; k <= 0; bk <= 0; clr; end else begin pv <= {pv[0], s == R}; pb <= {pb[0], bk}; if (pv[0]) acc <= acc + 32'($signed(rq[pb[0]]));
    case (s) I: if (go) begin s <= len == 0 ? D : A; p <= base; k <= len; bk <= base[0]; end A: begin s <= R; acc <= '0; end R: begin adv(stride); if (k == 1) s <= W0; end W0: if (pv == 0) s <= D; D: s <= I; default: s <= s_t'(0); endcase end
  assign done = s == D; assign dbg = p;
endmodule
