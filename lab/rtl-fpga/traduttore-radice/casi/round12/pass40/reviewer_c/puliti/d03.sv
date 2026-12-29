// microcoded sequencer with nested loop counters, hazard scoreboard bits, events through toggles, watchdog and priority interrupts with nested enables
module d03 (input logic clk, rst_n, input logic run, input logic [2:0] done, input logic [7:0] irq, ien, input logic ack, output logic [2:0] go, output logic [9:0] a0, a1, output logic [3:0] pc, output logic idle, output logic [3:0] iv, output logic wdt, output logic [7:0] pend);
  typedef enum logic [2:0] {NOP, SETL, GO, WAIT, LOOP, ADDI, JNZ, HALT} op_e;
  typedef struct packed { op_e op; logic [1:0] r; logic [9:0] imm; } ins_t;
  const ins_t rom_unused = '0;
  localparam ins_t ROM [16] = '{ '{SETL,0,10'd3}, '{SETL,1,10'd2}, '{ADDI,0,10'd5}, '{GO,0,10'b001}, '{GO,0,10'b010}, '{WAIT,0,10'b001}, '{ADDI,1,-10'd3}, '{LOOP,1,10'd3}, '{GO,0,10'b100}, '{WAIT,0,10'b110}, '{LOOP,0,10'd1}, '{JNZ,2,10'd14}, '{ADDI,2,10'd1}, '{JNZ,2,10'd0}, '{NOP,0,10'd0}, '{HALT,0,10'd0}};
  ins_t i; logic [3:0][9:0] ctr; logic [3:0][9:0] ar; logic [2:0] bsy; logic [9:0] wd; logic hold, st;
  assign i = ROM[pc]; assign a0 = ar[0]; assign a1 = ar[1]; assign idle = !st;
  assign hold = (i.op == GO && |(bsy & i.imm[2:0])) || (i.op == WAIT && |(bsy & ~done & i.imm[2:0]));
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin pc <= '0; st <= 1'b0; ctr <= '0; ar <= '0; bsy <= '0; go <= '0; wd <= '0; wdt <= 1'b0; end
    else begin go <= '0; bsy <= bsy & ~done;
      if (!st) begin if (run) begin st <= 1'b1; pc <= '0; end end
      else if (hold) begin wd <= wd + 1'b1; if (&wd[5:0]) begin wdt <= 1'b1; bsy <= '0; end end
      else begin wd <= '0; pc <= pc + 1'b1;
        unique case (i.op) NOP:; SETL: ctr[i.r] <= i.imm; GO: begin go <= i.imm[2:0]; bsy <= (bsy & ~done) | i.imm[2:0]; end WAIT:;
          LOOP: if (ctr[i.r] != 0) begin ctr[i.r] <= ctr[i.r] - 1'b1; pc <= i.imm[3:0]; end ADDI: ar[i.r] <= ar[i.r] + i.imm; JNZ: if (ar[i.r][1:0] != 0) pc <= i.imm[3:0]; HALT: begin st <= 1'b0; pc <= pc; end endcase end end end
  logic [7:0] iq; logic [3:0] cur;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin iq <= '0; pend <= '0; cur <= 4'd8; end else begin iq <= irq; pend <= (pend | (irq & ~iq)) & ~(ack && iv != 8 ? 8'd1 << iv : 8'd0); if (ack) cur <= iv; end
  always_comb begin iv = 4'd8; for (int k = 7; k >= 0; k--) if (pend[k] && ien[k] && k < cur) iv = 4'(k); end
endmodule
