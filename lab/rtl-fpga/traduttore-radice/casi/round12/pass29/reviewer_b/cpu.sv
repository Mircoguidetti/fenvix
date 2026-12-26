package rv; typedef enum logic [6:0] {LUI=7'h37, AUIPC=7'h17, JAL=7'h6f, JALR=7'h67, BR=7'h63, LD=7'h03, ST=7'h23, OPI=7'h13, OP=7'h33, SYS=7'h73} opc_e;
typedef struct packed {logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; opc_e op;} ins_t;
typedef struct packed {logic v; ins_t i; logic [31:0] pc, a, b, imm; logic we;} dx_t; typedef struct packed {logic v, we, ld; logic [2:0] f3; logic [4:0] rd; logic [31:0] y; logic [1:0] lo;} xw_t;
function automatic logic [31:0] immg(input logic [31:0] i); case (opc_e'(i[6:0])) LUI, AUIPC: return {i[31:12], 12'b0}; JAL: return 32'($signed({i[31], i[19:12], i[20], i[30:21], 1'b0})); BR: return 32'($signed({i[31], i[7], i[30:25], i[11:8], 1'b0})); ST: return 32'($signed({i[31:25], i[11:7]})); default: return 32'($signed(i[31:20])); endcase endfunction endpackage
module alu import rv::*; (input [31:0] a, b, input [2:0] f3, input alt, output logic [31:0] y, output logic lt, ltu, eq); assign lt = $signed(a) < $signed(b), ltu = a < b, eq = a == b;
always_comb unique case (f3) 0: y = alt ? a - b : a + b; 1: y = a << b[4:0]; 2: y = 32'(lt); 3: y = {31'b0, ltu}; 4: y = a ^ b; 5: y = alt ? $signed(a) >>> b[4:0] : a >> b[4:0]; 6: y = a | b; 7: y = a & b; endcase endmodule
module cpu import rv::*; #(parameter RESET = 32'h80) (input clk, rst, output [31:0] ia, input [31:0] id, output logic [31:0] da, dw, output logic [3:0] dbe, output logic dwe, dre, input [31:0] dr, input stall, output logic [31:0] csr);
logic [31:0] pc, fpc; logic fv; dx_t x; xw_t w; logic [31:0] rf [0:31]; logic flush; logic [31:0] tgt, y, wb; logic [31:0] mc [2:0]; logic lt, ltu, eq; ins_t d; assign d = ins_t'(id); assign ia = pc;
wire haz = x.v & (x.i.op == LD) & (x.i.rd != 0) & ((x.i.rd == d.rs1) | (x.i.rd == d.rs2)); wire hold = stall | haz;
always_ff @(posedge clk) if (rst) begin pc <= RESET; fv <= 0; end else if (flush) begin pc <= tgt; fv <= 0; end else if (!hold) begin pc <= pc + 4; fpc <= pc; fv <= 1; end
function automatic logic [31:0] rd(input logic [4:0] r); if (r == 0) return 0; if (w.v && w.we && w.rd == r) return wb; return rf[r]; endfunction
always_ff @(posedge clk) if (rst | flush) x.v <= 0; else if (!stall) begin x.v <= fv & ~haz; x.i <= d; x.pc <= fpc; x.a <= rd(d.rs1); x.b <= rd(d.rs2); x.imm <= immg(id); x.we <= !(d.op inside {BR, ST, SYS}); end
logic [31:0] fa, fb; always_comb begin fa = x.a; fb = x.b; if (w.v && w.we && w.rd != 0) begin if (w.rd == x.i.rs1) fa = wb; if (w.rd == x.i.rs2) fb = wb; end end
wire imm_ = x.i.op inside {OPI, LD, ST, JALR}; alu u(.a(x.i.op == AUIPC ? x.pc : x.i.op == LUI ? 0 : fa), .b(imm_ | x.i.op inside {AUIPC, LUI} ? x.imm : fb), .f3(x.i.op inside {OP, OPI, BR} && x.i.op != BR ? x.i.f3 : 3'd0), .alt(x.i.f7[5] & (x.i.op == OP | x.i.op == OPI & x.i.f3 == 5)), .y, .lt(), .ltu(), .eq()); assign lt = $signed(fa) < $signed(fb), ltu = fa < fb, eq = fa == fb;
logic tk; always_comb case (x.i.f3) 3'b000: tk = eq; 3'b001: tk = !eq; 3'b100: tk = lt; 3'b101: tk = !lt; 3'b110: tk = ltu; 3'b111: tk = !ltu; default: tk = 0; endcase
assign flush = x.v & !stall & (x.i.op == JAL | x.i.op == JALR | (x.i.op == BR & tk)); assign tgt = x.i.op == JALR ? (fa + x.imm) & ~32'd1 : x.pc + x.imm;
always_comb begin da = {y[31:2], 2'b0}; dwe = x.v & (x.i.op == ST) & ~stall; dre = x.v & (x.i.op == LD) & ~stall; dw = fb << {y[1:0], 3'b0}; dbe = '0; case (x.i.f3[1:0]) 0: dbe[y[1:0]] = 1; 1: dbe = 4'b11 << {y[1], 1'b0}; 2: dbe = '1; default: ; endcase end
always_ff @(posedge clk) if (rst) w <= '0; else if (!stall) w <= '{v: x.v, we: x.we, ld: x.i.op == LD, f3: x.i.f3, rd: x.i.rd, y: x.i.op inside {JAL, JALR} ? x.pc + 4 : y, lo: y[1:0]};
wire [31:0] sh = dr >> (8 * w.lo); always_comb begin wb = w.y; if (w.ld) case (w.f3) 0: wb = {{24{sh[7]}}, sh[7:0]}; 1: wb = {{16{sh[15]}}, sh[15:0]}; 4: wb = 32'(sh[7:0]); 5: wb = 32'(sh[15:0]); default: wb = dr; endcase end
always_ff @(posedge clk) if (w.v & w.we & |w.rd) rf[w.rd] <= wb;
always_ff @(posedge clk) if (rst) mc <= '{default: 0}; else begin {mc[1], mc[0]} <= {mc[1], mc[0]} + 1; if (w.v) mc[2]++; end assign csr = id[31] ? mc[2] : mc[id[20]]; endmodule
