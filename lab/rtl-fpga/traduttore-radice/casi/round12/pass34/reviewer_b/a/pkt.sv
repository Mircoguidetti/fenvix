package p; typedef struct packed { logic [3:0] op; union packed { struct packed { logic signed [7:0] imm; logic [3:0] rs; } i; logic [2:0][3:0] r; } u; logic v; } ins_t; typedef enum logic [3:0] {ADD=1,SUB,MUL=7,SH,CMP} op_e;
 function automatic int alu(op_e o, int a, int b); case (o) ADD: return a+b; SUB: return a-b; MUL: return a*b; SH: return b[5] ? a >>> b[4:0] : a << b[4:0]; CMP: return a < b; default: return ~a; endcase endfunction endpackage
module t import p::*;(input logic clk, input ins_t i, output logic [31:0] y, output logic [16:0] dbg, output logic neg);
 ins_t q; int rf [16]; int a, b, w; initial foreach (rf[k]) rf[k] = k*k - 40; 
 always_ff @(posedge clk) begin q <= i; if (q.v && q.op inside {[ADD:MUL],SH,CMP}) rf[q.u.r[2]] <= w; end
 always_comb begin a = rf[q.u.r[0]]; b = q.op[3] ? int'(q.u.i.imm) : rf[q.u.r[1]]; w = alu(op_e'(q.op), a, b); end
 assign y = w, dbg = q, neg = w < 0;
endmodule
