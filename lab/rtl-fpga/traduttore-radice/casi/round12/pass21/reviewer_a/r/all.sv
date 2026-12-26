package u_pkg;
  typedef enum logic [2:0] {OP_ADD, OP_SUB, OP_AND, OP_OR, OP_SLL, OP_SRA, OP_SLT, OP_NOP} op_e;
  typedef struct packed {op_e op; logic [4:0] rd, rs1, rs2; logic imm_sel; logic [12:0] imm;} insn_t;
  localparam int unsigned XLEN = 32;
  localparam logic [7:0] PRIO [4] = '{8'd3, 8'd1, 8'd2, 8'd0};
  function automatic int unsigned clamp(int unsigned v, lo, hi); return v < lo ? lo : v > hi ? hi : v; endfunction
  function automatic logic [31:0] alu(op_e op, logic [31:0] a, b);
    unique case (op) OP_ADD: return a + b; OP_SUB: return a - b; OP_AND: return a & b; OP_OR: return a | b; OP_SLL: return a << b[4:0]; OP_SRA: return $signed(a) >>> b[4:0]; OP_SLT: return {31'b0, $signed(a) < $signed(b)}; default: return '0; endcase
  endfunction
  function automatic logic [15:0] crc16(logic [15:0] c, logic [7:0] d);
    for (int i = 7; i >= 0; i--) c = {c[14:0], 1'b0} ^ ((c[15] ^ d[i]) ? 16'h1021 : 16'h0); return c;
  endfunction
endpackage
module core import u_pkg::*; #(parameter int DEPTH = 32)(input logic clk, rst_n, input logic [31:0] iw, input logic valid, output logic [31:0] res, output logic busy);
  insn_t i; assign i = insn_t'(iw); logic [XLEN-1:0] rf [DEPTH]; logic [31:0] a, b; op_e op_q; logic [4:0] rd_q; logic v_q; logic [31:0] ex;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v_q <= 0; op_q <= OP_NOP; rd_q <= '0; a <= '0; b <= '0; end else begin
    v_q <= valid; if (valid) begin op_q <= i.op; rd_q <= i.rd; a <= (v_q && rd_q == i.rs1 && rd_q != 0) ? ex : rf[i.rs1]; b <= i.imm_sel ? 32'(signed'(i.imm)) : (v_q && rd_q == i.rs2 && rd_q != 0) ? ex : rf[i.rs2]; end end
  assign ex = alu(op_q, a, b);
  always_ff @(posedge clk) if (v_q && rd_q != 0) rf[rd_q] <= ex; else rf[0] <= '0;
  assign res = ex; assign busy = v_q;
endmodule
module fifo #(parameter W = 8, parameter D = 8, localparam A = $clog2(D))(input logic clk, rst_n, push, pop, input logic [W-1:0] din, output logic [W-1:0] dout, output logic full, empty, output logic [A:0] level);
  logic [W-1:0] mem [D]; logic [A:0] wp, rp; assign level = wp - rp; assign full = level == (A+1)'(D); assign empty = wp == rp; assign dout = mem[rp[A-1:0]];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {wp, rp} <= '0; else begin if (push && !full) begin mem[wp[A-1:0]] <= din; wp <= wp + 1'b1; end if (pop && !empty) rp <= rp + 1'b1; end
endmodule
module rr #(parameter N = 4)(input logic clk, rst_n, input logic [N-1:0] req, output logic [N-1:0] gnt);
  logic [N-1:0] mask, mreq, mg, ug; assign mreq = req & mask; assign mg = mreq & (~mreq + 1'b1); assign ug = req & (~req + 1'b1); assign gnt = |mreq ? mg : ug;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) mask <= '1; else if (|gnt) mask <= ~((gnt - 1'b1) | gnt);
endmodule
module cdc(input logic wclk, rclk, rst_n, input logic d, output logic q, pulse); logic t, s1, s2, s3; always_ff @(posedge wclk or negedge rst_n) if (!rst_n) t <= 0; else t <= t ^ d; always_ff @(posedge rclk or negedge rst_n) if (!rst_n) {s3, s2, s1} <= '0; else {s3, s2, s1} <= {s2, s1, t}; assign q = s2; assign pulse = s2 ^ s3; endmodule
module div(input logic clk, rst_n, start, input logic [15:0] n, d, output logic [15:0] q, r, output logic done);
  logic [4:0] cnt; logic [15:0] dd; logic [16:0] sub; assign sub = {r, q[15]} - {1'b0, dd};
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cnt <= '0; q <= '0; r <= '0; dd <= '0; done <= 0; end else begin done <= cnt == 1; if (start && cnt == 0) begin cnt <= 5'd16; q <= n; r <= '0; dd <= d; end else if (cnt != 0) begin cnt <= cnt - 1'b1; if (!sub[16]) begin r <= sub[15:0]; q <= {q[14:0], 1'b1}; end else begin r <= {r[14:0], q[15]}; q <= {q[14:0], 1'b0}; end end end
endmodule
module uart #(parameter int CLKS = 4)(input logic clk, rst_n, input logic [7:0] d, input logic go, output logic tx, rdy);
  localparam int CW = $clog2(CLKS); typedef enum {IDLE, START, DATA, STOP} st_e; st_e st, nx; logic [CW-1:0] c; logic [2:0] b; logic [7:0] sh; wire tick = c == CW'(CLKS - 1);
  always_comb begin nx = st; tx = 1'b1; case (st) IDLE: if (go) nx = START; START: begin tx = 0; if (tick) nx = DATA; end DATA: begin tx = sh[0]; if (tick && &b) nx = STOP; end STOP: if (tick) nx = IDLE; endcase end
  assign rdy = st == IDLE; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= IDLE; c <= '0; b <= '0; sh <= '0; end else begin st <= nx; c <= (st == IDLE || tick) ? '0 : c + 1'b1; if (st == IDLE && go) sh <= d; else if (st == DATA && tick) begin sh <= sh >> 1; b <= b + 1'b1; end end
endmodule
module regs import u_pkg::*;(input logic clk, rst_n, input logic psel, penable, pwrite, input logic [7:0] paddr, input logic [31:0] pwdata, input logic [3:0] pstrb, output logic [31:0] prdata, output logic pready, pslverr);
  localparam logic [15:0] SEED = crc16(16'hffff, 8'h31); localparam int LIM = clamp(PRIO[0] * 5, 4, 12); logic [3:0][31:0] r; logic [LIM-1:0] cnt; assign pready = 1; assign pslverr = psel && penable && paddr[7:4] != 0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r <= '0; r[1] <= {16'd0, SEED}; cnt <= '0; end else begin cnt <= cnt + 1; if (psel && penable && pwrite && !pslverr) for (int k = 0; k < 4; k++) if (pstrb[k]) r[paddr[3:2]][8*k +: 8] <= pwdata[8*k +: 8]; end
  always_comb case (paddr[7:4]) 0: prdata = r[paddr[3:2]]; 1: prdata = 32'(cnt); default: prdata = 32'(PRIO[paddr[1:0]]); endcase
endmodule
