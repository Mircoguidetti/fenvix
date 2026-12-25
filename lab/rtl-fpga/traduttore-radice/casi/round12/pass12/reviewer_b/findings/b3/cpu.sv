//T rv32
//T mips5
//T stackm
//T cg
//T cgneg
//T clkdiv
//T cdc
//T lfsrclk
//T ddr
//T gatedreg
package rv; typedef enum logic [6:0] {LUI=7'h37,AUIPC=7'h17,JAL=7'h6f,JALR=7'h67,BR=7'h63,LD=7'h03,ST=7'h23,OPI=7'h13,OP=7'h33} opc_e;
 typedef struct packed { logic [31:0] pc; logic [31:0] ir; logic v; } ifid_t; typedef struct packed { logic [31:0] pc, a, b, imm; logic [4:0] rd, rs1, rs2; logic [2:0] f3; logic f7; opc_e op; logic v; } idex_t; typedef struct packed { logic [31:0] res, sd; logic [4:0] rd; logic [2:0] f3; logic we, ld, st; } exmem_t; typedef struct packed {logic [31:0] res; logic [4:0] rd; logic we;} memwb_t;
 function automatic logic [31:0] alu(input logic [31:0] a, b, input logic [2:0] f3, input logic alt); unique case (f3) 0: return alt ? a - b : a + b; 1: return a << b[4:0]; 2: return {31'b0, $signed(a) < $signed(b)}; 3: return {31'b0, a < b}; 4: return a ^ b; 5: return alt ? $signed(a) >>> b[4:0] : a >> b[4:0]; 6: return a | b; 7: return a & b; endcase endfunction
 function automatic logic [31:0] immg(input logic [31:0] i); case (i[6:0]) LUI, AUIPC: return {i[31:12],12'b0}; JAL: return {{12{i[31]}},i[19:12],i[20],i[30:21],1'b0}; BR: return {{20{i[31]}},i[7],i[30:25],i[11:8],1'b0}; ST: return {{21{i[31]}},i[30:25],i[11:7]}; default: return {{21{i[31]}},i[30:20]}; endcase endfunction
endpackage
module rv32 import rv::*; (input logic clk, rst_n, output logic [31:0] iaddr, input logic [31:0] idata, output logic [31:0] daddr, dwdata, output logic [3:0] dbe, output logic dwe, input logic [31:0] drdata, input logic dready, output logic [31:0] cyc);
 logic [31:0] pc, rf [1:31]; ifid_t d; idex_t x, xn; exmem_t m; memwb_t w; logic stall, flush, taken; logic [31:0] tgt, fa, fb, res, ldv;
 wire hold = (m.ld | m.st) & ~dready;
 always_comb begin xn = '0; xn.v = d.v; xn.pc = d.pc; xn.op = opc_e'(d.ir[6:0]); xn.rd = d.ir[11:7]; xn.rs1 = d.ir[19:15]; xn.rs2 = d.ir[24:20]; xn.f3 = d.ir[14:12]; xn.f7 = d.ir[30]; xn.imm = immg(d.ir);
  xn.a = xn.rs1 == 0 ? 0 : (w.we && w.rd == xn.rs1) ? w.res : rf[xn.rs1]; xn.b = xn.rs2 == 0 ? 0 : (w.we && w.rd == xn.rs2) ? w.res : rf[xn.rs2]; end
 assign stall = x.v && x.op == LD && x.rd != 0 && (x.rd == d.ir[19:15] || x.rd == d.ir[24:20]);
 always_comb begin fa = x.a; fb = x.b; if (m.we && !m.ld && m.rd != 0) begin if (m.rd == x.rs1) fa = m.res; if (m.rd == x.rs2) fb = m.res; end if (w.we && w.rd != 0) begin if (w.rd == x.rs1 && !(m.we && m.rd == x.rs1)) fa = w.res; if (w.rd == x.rs2 && !(m.we && m.rd == x.rs2)) fb = w.res; end end
 always_comb begin taken = 0; tgt = x.pc + x.imm; res = 'x; case (x.op) LUI: res = x.imm; AUIPC: res = tgt; JAL: begin res = x.pc+4; taken = 1; end JALR: begin res = x.pc+4; taken = 1; tgt = (fa + x.imm) & ~32'd1; end
   BR: begin res = 0; case (x.f3) 0: taken = fa == fb; 1: taken = fa != fb; 4: taken = $signed(fa) < $signed(fb); 5: taken = $signed(fa) >= $signed(fb); 6: taken = fa < fb; 7: taken = fa >= fb; default: taken = 0; endcase end
   LD, ST: res = fa + x.imm; OPI: res = alu(fa, x.imm, x.f3, x.f7 & x.f3 == 5); OP: res = alu(fa, fb, x.f3, x.f7); default: res = 0; endcase if (!x.v) taken = 0; end
 assign flush = taken; assign iaddr = pc;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pc <= 32'h8000_0000; d <= '0; x <= '0; m <= '0; w <= '0; cyc <= 0; end else begin cyc <= cyc + 1; if (!hold) begin
   if (flush) pc <= tgt; else if (!stall) pc <= pc + 4; if (flush) d.v <= 0; else if (!stall) d <= '{pc: pc, ir: idata, v: 1'b1}; if (flush | stall) begin x <= '0; end else x <= xn;
   m <= '{res: res, sd: fb, rd: x.rd, f3: x.f3, we: x.v && !(x.op inside {BR, ST}) && x.rd != 0, ld: x.v && x.op == LD, st: x.v && x.op == ST}; w <= '{m.ld ? ldv : m.res, m.rd, m.we}; end end
 always_ff @(posedge clk) if (w.we && w.rd != 0) rf[w.rd] <= w.res;
 always_comb begin logic [31:0] s; s = drdata >> {m.res[1:0],3'b0}; case (m.f3) 0: ldv = 32'(signed'(s[7:0])); 1: ldv = 32'(signed'(s[15:0])); 4: ldv = {24'b0,s[7:0]}; 5: ldv = {16'b0,s[15:0]}; default: ldv = s; endcase
  dbe = (m.f3[1:0] == 0 ? 4'b1 : m.f3[1:0] == 1 ? 4'b11 : 4'hf) << m.res[1:0]; dwdata = m.sd << {m.res[1:0], 3'b0}; end
 assign daddr = {m.res[31:2],2'b0}, dwe = m.st;
endmodule
module mips5 (input clk, reset, input [15:0] ins, output [7:0] pc_o, output reg [15:0] acc); reg [7:0] pc; reg [15:0] r[0:7]; reg [15:0] A, B; reg [15:0] ir, ir2; reg [15:0] y; integer i; reg wb; reg [2:0] wr; reg [7:0] dm[0:31];
 initial begin for (i=0;i<8;i=i+1) r[i] = 0; end assign pc_o = pc;
 always @(posedge clk) begin if (reset) begin pc = 0; ir <= 0; ir2 <= 0; wb = 0; end else begin ir <= ins; pc = pc + 1; if (wb) r[wr] = y; wb = 1; A = r[ir[11:9]]; B = ir[15] ? {{10{ir[5]}},ir[5:0]} : r[ir[8:6]]; wr = ir[2:0]; case (ir[14:12]) 0: y = A+B; 1: y = A-B; 2: y = A&B; 3: y = {A[7:0],B[7:0]}; 4: begin y = {8'h0, dm[A[4:0]]}; end 5: begin dm[A[4:0]] = B[7:0]; wb = 0; end 6: begin if (A == 0) pc = pc + B[7:0]; wb = 0; y = 0; end default: y = A*B; endcase acc <= y; ir2 <= ir; end end endmodule
module stackm (input logic clk, rst, input logic [3:0] op, input logic [7:0] imm, output logic [7:0] tos, output logic err); logic [7:0] st [16]; logic [4:0] sp; wire [3:0] t = sp[3:0]-4'd1, n = sp[3:0]-4'd2;
 task automatic bin(input logic [7:0] v); if (sp < 2) err <= 1; else begin st[n] <= v; sp <= sp - 1; end endtask
 always_ff @(posedge clk) if (rst) begin sp <= 0; err <= 0; end else case (op) 0:; 1: if (sp[4]) err <= 1; else begin st[sp[3:0]] <= imm; sp <= sp+1; end 2: bin(st[n]+st[t]); 3: bin(st[n]-st[t]); 4: bin(st[n]&st[t]); 5: if (sp==0) err<=1; else sp<=sp-1; 6: begin st[n]<=st[t]; st[t]<=st[n]; end 7: bin(8'(st[n]*st[t])); default: if (sp!=0) st[t] <= {st[t][6:0],^st[t]}; endcase
 assign tos = sp == 0 ? 8'h0 : st[t]; endmodule
module icg(input logic ck, e, te, output logic q); logic l; always_latch if (!ck) l <= e | te; assign q = ck & l; endmodule
module cg (input logic clk, rst_n, te, input logic [3:0] en, input logic [7:0] d, output logic [31:0] q, output logic [7:0] s); logic [3:0] gc; logic top;
 icg t(.ck(clk), .e(|en), .te, .q(top)); for (genvar i=0;i<4;i++) begin : g logic gck; icg u(.ck(top), .e(en[i]), .te, .q(gck)); always_ff @(posedge gck or negedge rst_n) if (!rst_n) q[i*8+:8] <= 0; else q[i*8+:8] <= d + i; end
 always_ff @(posedge top) s <= q[7:0] ^ q[31:24]; endmodule
module cgneg (input clk, en, input [3:0] d, output reg [3:0] a, b, output c); reg l; always @(clk or en) if (clk) l = en; wire g = clk | ~l; always @(negedge g) a <= d; always @(posedge g) b <= a; assign c = ^a; endmodule
module clkdiv (input logic clk, rst_n, input logic [3:0] d, output logic [3:0] q, r, output logic c2, c4); always_ff @(posedge clk or negedge rst_n) if (!rst_n) c2 <= 0; else c2 <= ~c2; always_ff @(posedge c2 or negedge rst_n) if (!rst_n) c4 <= 0; else c4 <= ~c4; always_ff @(posedge c4 or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d; always_ff @(posedge clk) r <= q; endmodule
module cdc (input logic ca, cb, rn, input logic pa, input logic [7:0] da, output logic pb, output logic [7:0] db, output logic busy); logic ta, a1, a2; logic [2:0] sy; logic [7:0] h; logic [1:0] rsb; wire rb = rsb[1];
 always_ff @(posedge cb or negedge rn) if (!rn) rsb <= 0; else rsb <= {rsb[0],1'b1};
 always_ff @(posedge ca or negedge rn) if (!rn) begin ta <= 0; h <= 0; {a2,a1} <= 0; end else begin {a2,a1} <= {a1,sy[2]}; if (pa & ~busy) begin ta <= ~ta; h <= da; end end assign busy = ta ^ a2;
 always_ff @(posedge cb or negedge rb) if (!rb) begin sy <= 0; pb <= 0; db <= 0; end else begin sy <= {sy[1:0],ta}; pb <= sy[2]^sy[1]; if (sy[2]^sy[1]) db <= h; end endmodule
module lfsrclk (input clk, output reg [15:0] l = 16'hACE1, output reg [7:0] n = 0); always @(posedge clk) l <= {l[14:0], l[15]^l[13]^l[12]^l[10]}; always @(posedge l[3]) n <= n + 1; endmodule
module ddr (input clk, input [7:0] d, input rst, output [7:0] q, output reg [15:0] w); reg [7:0] p, n; always @(posedge clk) if (rst) p <= 0; else p <= d; always @(negedge clk or posedge rst) if (rst) n <= 0; else n <= d; assign q = clk ? p : n; always @(posedge clk) w <= {n,p}; endmodule
module gatedreg (input logic clk, set_n, clr_n, input logic d, e, output logic q, qn); always_ff @(posedge clk, negedge set_n, negedge clr_n) if (!clr_n) q <= 0; else if (!set_n) q <= 1; else if (e) q <= d; assign qn = ~q; endmodule
