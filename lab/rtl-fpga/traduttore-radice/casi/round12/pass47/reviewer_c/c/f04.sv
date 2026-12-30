// microcoded sequencer, enums, tasks with output args, nested functions, unique0 case, streaming ops, array slices
package mc; typedef enum logic [3:0] {NOP, LD, ST, MAC, JMP, BNZ, SET, HALT} o_e; typedef struct packed {o_e o; logic [2:0] a, b; logic [21:0] imm;} i_t; endpackage
module f04 import mc::*; (input logic clk, rst_n, we, input logic [5:0] wa, input i_t wi, input logic go, output logic [5:0] pc, output logic [7:0][31:0] r, output logic run, output logic [31:0] out, output logic [7:0] rev);
  i_t im [64]; i_t ir; logic v; logic [31:0] rf [8]; logic z;
  task automatic alu(input i_t i, input logic [31:0] a, b, output logic [31:0] y, output logic w); w = 1; unique0 case (i.o) MAC: y = a * b + 32'($signed(i.imm)); SET: y = 32'($signed(i.imm)); LD: y = {<<8{a ^ {10'b0, i.imm}}}; default: begin y = '0; w = 0; end endcase endtask
  always_ff @(posedge clk) if (we) im[wa] <= wi;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pc <= 0; run <= 0; v <= 0; ir <= i_t'('0); rf <= '{default: '0}; out <= 0; end else begin automatic logic [31:0] y; automatic logic w;
     if (go && !run) begin run <= 1; pc <= 0; v <= 0; end else if (run) begin ir <= im[pc]; v <= 1; pc <= pc + 1; if (v) begin alu(ir, rf[ir.a], rf[ir.b], y, w); if (w) rf[ir.a] <= y; case (ir.o) JMP: begin pc <= ir.imm[5:0]; v <= 0; end BNZ: if (|rf[ir.a]) begin pc <= ir.imm[5:0]; v <= 0; end ST: out <= rf[ir.b] ^ ir.imm; HALT: begin run <= 0; v <= 0; end default: ; endcase end end end
  always_comb for (int i = 0; i < 8; i++) r[i] = rf[i]; assign rev = {<<{out[7:0]}};
endmodule
