package p; typedef enum logic [2:0] {ADD, SUB, AND_, OR_, SLT, SRA_, MUL, NOP} op_t; typedef struct packed { op_t op; logic [2:0] rd, rs, rt; logic imm; logic [7:0] k; } ins_t; endpackage
module alu import p::*; (input op_t op, input signed [15:0] a, b, output logic signed [15:0] y, output logic z);
 always_comb begin unique case (op) ADD: y = a + b; SUB: y = a - b; AND_: y = a & b; OR_: y = a | b; SLT: y = {15'b0, a < b}; SRA_: y = a >>> b[3:0]; MUL: y = a * b; default: y = a; endcase z = y == '0; end
endmodule
module t import p::*; (input clk, rst_n, input [20:0] raw, input vld, output logic [15:0] wb, output logic zf, output logic [15:0] r1);
 ins_t i, d; logic [15:0] rf [8]; logic [15:0] a, b, y; logic dv, xv, z; logic [2:0] xrd; logic [15:0] xy; assign i = ins_t'(raw);
 assign a = (xv && xrd == d.rs && |d.rs) ? xy : rf[d.rs]; assign b = d.imm ? 16'(signed'(d.k)) : (xv && xrd == d.rt && d.rt != 0) ? xy : rf[d.rt];
 alu u(.op(d.op), .a, .b, .y, .z);
 always_ff @(posedge clk, negedge rst_n) if (!rst_n) begin dv <= 0; xv <= 0; zf <= 0; foreach (rf[k]) rf[k] <= '0; end else begin
  dv <= vld; if (vld) d <= i; xv <= dv && d.op != NOP; xrd <= d.rd; xy <= y; if (dv) zf <= z; if (xv && xrd != 0) rf[xrd] <= xy; end
 assign wb = xy, r1 = rf[1];
endmodule
