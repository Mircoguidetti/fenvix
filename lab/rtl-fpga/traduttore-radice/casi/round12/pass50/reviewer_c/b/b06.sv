// command processor: nested FSM with enums of the package, arrays of enum, hardware loop stack, register file of counters, jump table, `inside`, tasks that write registers
package cp_pkg; typedef enum logic [3:0] {NOP, LOOP, END_L, SETR, ADDR, JNZ, LD, ST, BAR, HALT} op_e; typedef struct packed { op_e op; logic [3:0] rd, rs; logic [19:0] imm; } ins_t;
  typedef struct packed { logic [7:0] pc; logic [15:0] n; } lp_t; typedef enum {S_IDLE, S_FETCH, S_EX, S_WAIT, S_DONE} st_e; endpackage
module b06 import cp_pkg::*; (input logic clk, rst_n, input logic iw, input logic [7:0] ia, input ins_t id, input logic go, output logic mreq, mwe, output logic [19:0] ma, output logic [15:0] md, input logic mack, input logic [15:0] mr, output logic done, err, output st_e st, output logic [15:0] r1);
  ins_t im [256]; ins_t ir; logic [7:0] pc; logic [15:0] rf [16]; lp_t stk [4]; logic [2:0] sp; op_e hist [4]; logic [3:0] out;
  task automatic push(input lp_t x); if (sp == 4) err <= 1; else begin stk[sp[1:0]] <= x; sp <= sp + 1; end endtask
  task automatic wr(input logic [3:0] r, input logic [15:0] v); if (r != 0) rf[r] <= v; endtask
  assign r1 = rf[1];
  always_ff @(posedge clk) if (iw) im[ia] <= id;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin st <= S_IDLE; pc <= 0; sp <= 0; err <= 0; done <= 0; mreq <= 0; mwe <= 0; ma <= 0; md <= 0; out <= 0; ir <= '0; foreach (rf[i]) rf[i] <= 0; foreach (hist[i]) hist[i] <= NOP; foreach (stk[i]) stk[i] <= '0; end
    else begin
      if (mack && out != 0) out <= out - 1;
      unique case (st)
        S_IDLE, S_DONE: if (go) begin st <= S_FETCH; pc <= 0; done <= 0; end
        S_FETCH: begin ir <= im[pc]; st <= S_EX; end
        S_EX: begin
          st <= S_FETCH; pc <= pc + 1; hist <= '{ir.op, hist[0], hist[1], hist[2]};
          case (ir.op) inside
            LOOP: push('{pc: pc + 8'd1, n: ir.imm[15:0]});
            END_L: if (sp == 0) err <= 1; else begin automatic logic [1:0] t = 2'(sp - 1); if (stk[t].n > 1) begin stk[t].n <= stk[t].n - 1; pc <= stk[t].pc; end else sp <= sp - 1; end
            SETR: wr(ir.rd, ir.imm[15:0]);
            ADDR: wr(ir.rd, rf[ir.rs] + ir.imm[15:0]);
            JNZ: if (rf[ir.rs] != 0) pc <= pc + ir.imm[7:0];
            [LD:ST]: begin mreq <= 1; mwe <= ir.op == ST; ma <= 20'(rf[ir.rs]) + ir.imm; md <= rf[ir.rd]; out <= out + 1; st <= S_WAIT; end
            BAR: if (out != 0) begin pc <= pc; st <= S_EX; end
            HALT: begin st <= S_DONE; done <= 1; end
            default: if (hist[3] inside {HALT, BAR}) err <= 1;
          endcase
        end
        S_WAIT: if (mack) begin mreq <= 0; if (!mwe) wr(ir.rd, mr); st <= S_FETCH; end
      endcase
    end
endmodule
