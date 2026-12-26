
package alu; typedef enum logic [1:0] {ADD, SUB, SHL, SLT} op_t; typedef struct packed {op_t op; logic [7:0] a; logic signed [7:0] b;} req_t; typedef req_t [1:0] req2_t; endpackage
module t_alu import alu::*; (input clk, input req2_t q, output logic [1:0][7:0] y1, e1); always_comb foreach (q[i]) unique case (q[i].op) ADD: y1[i] = q[i].a + q[i].b; SUB: y1[i] = q[i].a - q[i].b; SHL: y1[i] = q[i].a << q[i].b[2:0]; SLT: y1[i] = 8'($signed(q[i].a) < q[i].b); endcase
 always_comb for (int i = 0; i < 2; i++) begin logic [17:0] r; r = {q}[i*18 +: 18]; case (r[17:16]) 0: e1[i] = r[15:8] + r[7:0]; 1: e1[i] = r[15:8] - r[7:0]; 2: e1[i] = r[15:8] << r[2:0]; 3: e1[i] = (r[15] ^ r[7]) ? r[15] : r[15:8] < r[7:0]; endcase end endmodule
