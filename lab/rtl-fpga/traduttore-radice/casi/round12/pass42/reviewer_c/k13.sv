// t rst_n clk=2
// decoder with package constants tables of structs, fifo of structs unpacked, instr queue w/ 2 enq 2 deq, hazard check, ff with enum arrays
package ip; typedef enum logic [2:0] {NOP, CONV, POOL, ELT, DMAR, DMAW, SYNC, HALT} op_e; typedef struct packed {logic [2:0] u; logic wr; logic [1:0] nsrc; logic [3:0] lat;} info_t; localparam info_t INFO [8] = '{NOP:'{0,0,0,1}, CONV:'{1,1,2,9}, POOL:'{2,1,1,4}, ELT:'{2,1,2,3}, DMAR:'{3,1,0,7}, DMAW:'{3,0,1,5}, SYNC:'{0,0,0,2}, HALT:'{4,0,0,15}}; typedef struct packed {op_e op; logic [3:0] d, s1, s2; logic [15:0] imm;} ins_t; endpackage
module t import ip::*; #(parameter int Q=8) (input logic clk, rst_n, input logic [1:0] iv, input ins_t [1:0] i, output logic [1:0] ir, output logic isv, output ins_t is, output logic [4:0] ub, output logic [15:0] rb, output logic hlt);
 ins_t q [Q]; logic [2:0] h, t; logic [3:0] n; logic [3:0] tm [16]; logic [3:0] ut [5]; info_t f; ins_t hd; assign hd = q[h]; assign f = INFO[hd.op]; assign ir = {n <= Q-2, n <= Q-1};
 always_comb begin rb='0; foreach (tm[k]) rb[k] = |tm[k]; foreach (ut[k]) ub[k] = ut[k] != 0; end
 logic hz; always_comb begin hz = ub[f.u] & (f.u != 0); if (f.nsrc >= 1) hz |= rb[hd.s1]; if (f.nsrc == 2) hz |= rb[hd.s2]; if (f.wr) hz |= rb[hd.d]; if (hd.op == SYNC) hz = |rb || |ub; end
 assign isv = n != 0 && !hz && !hlt; assign is = isv ? hd : '{op:NOP, default:'0}; wire [1:0] ac = {iv[1] & iv[0] & ir[1], iv[0] & ir[0]};
 always_ff @(posedge clk) begin if (ac[0]) q[t] <= i[0]; if (ac[1]) q[t + 3'd1] <= i[1]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h<='0; t<='0; n<='0; hlt<=0; tm<='{default:'0}; ut<='{default:'0}; end else begin t <= t + 3'(ac[0]) + 3'(ac[1]); h <= h + 3'(isv); n <= n + 4'($countones(ac)) - 4'(isv); foreach (tm[k]) if (tm[k] != 0) tm[k] <= tm[k] - 1; foreach (ut[k]) if (ut[k] != 0) ut[k] <= ut[k] - 1; if (isv) begin if (f.wr) tm[hd.d] <= f.lat; ut[f.u] <= f.lat >> 1; hlt <= hd.op == HALT; end end
endmodule
