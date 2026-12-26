package rv; 
 typedef enum logic [6:0] {LUI=7'h37, AUIPC=7'h17, JAL=7'h6f, JALR=7'h67, BR=7'h63, LD=7'h03, ST=7'h23, OPI=7'h13, OP=7'h33} opc_e;
 typedef enum logic [3:0] {ADD, SUB, SLL, SLT, SLTU, XORR, SRL, SRA, ORR, ANDD} alu_e;
 typedef struct packed {logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; opc_e op;} ins_t;
 function automatic logic [31:0] imm(input logic [31:0] i);
  unique case (opc_e'(i[6:0]))
   LUI, AUIPC: return {i[31:12], 12'b0};
   JAL: return {{12{i[31]}}, i[19:12], i[20], i[30:21], 1'b0};
   BR: return 32'(signed'({i[31], i[7], i[30:25], i[11:8], 1'b0}));
   ST: return 32'(signed'({i[31:25], i[11:7]}));
   default: return 32'(signed'(i[31:20]));
  endcase
 endfunction
 function automatic logic [31:0] alu(input alu_e o, input logic [31:0] a, b);
  case (o) ADD: alu = a + b; SUB: alu = a - b; SLL: alu = a << b[4:0]; SLT: alu = 32'($signed(a) < $signed(b)); SLTU: alu = 32'(a < b);
   XORR: alu = a ^ b; SRL: alu = a >> b[4:0]; SRA: alu = $signed(a) >>> b[4:0]; ORR: alu = a | b; ANDD: alu = a & b; default: alu = 'x; endcase
 endfunction
endpackage
module top import rv::*; (input clk, rst_n, input [31:0] ins, input iv, input [31:0] rdata, output logic [31:0] pc, addr, wdata, output logic [3:0] be, output logic we, output [31:0] dbg, input [4:0] sel);
 ins_t i; assign i = ins; logic [31:0] x [32]; 
 wire [31:0] im = imm(ins); wire [31:0] a = i.rs1 == 0 ? 0 : x[i.rs1], b = |i.rs2 ? x[i.rs2] : '0; alu_e o; logic [31:0] r, npc, wb; logic wr, tk;
 always_comb begin
  o = ADD;
  if (i.op inside {OP, OPI}) case (i.f3) 0: o = i.op == OP && i.f7[5] ? SUB : ADD; 1: o = SLL; 2: o = SLT; 3: o = SLTU; 4: o = XORR; 5: o = i.f7[5] ? SRA : SRL; 6: o = ORR; 7: o = ANDD; endcase
 end
 assign r = alu(o, i.op inside {AUIPC, JAL} ? pc : i.op == LUI ? '0 : a, i.op == OP ? b : im);
 always_comb begin tk = 0; case (i.f3) 3'b000: tk = a == b; 3'b001: tk = a != b; 3'b100: tk = $signed(a) < $signed(b); 3'b101: tk = $signed(a) >= $signed(b); 3'b110: tk = a < b; 3'b111: tk = a >= b; default: ; endcase end
 always_comb begin
  npc = pc + 4; wr = 0; wb = r; we = 0; be = '0; addr = r; wdata = b << {r[1:0], 3'b0};
  unique case (i.op) LUI, AUIPC, OPI, OP: wr = 1; JAL: begin wr = 1; wb = pc + 4; npc = r; end JALR: begin wr = 1; wb = pc + 4; npc = {r[31:1], 1'b0}; end
   BR: if (tk) npc = pc + im; ST: begin we = iv; be = 4'((5'd1 << (1 << i.f3[1:0])) - 1) << r[1:0]; end
   LD: begin automatic logic [31:0] t = rdata >> (8 * r[1:0]); wr = 1; wb = i.f3[1:0] == 0 ? {{24{t[7] & ~i.f3[2]}}, t[7:0]} : i.f3[1:0] == 1 ? {{16{t[15] & ~i.f3[2]}}, t[15:0]} : t; end
   default: ; endcase
 end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) pc <= 32'h8000_0000; else if (iv) pc <= npc;
 always_ff @(posedge clk) if (iv && wr && i.rd != 0) x[i.rd] <= wb;
 assign dbg = x[sel];
endmodule
