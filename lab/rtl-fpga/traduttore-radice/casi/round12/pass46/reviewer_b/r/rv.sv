package rvp; typedef enum logic [6:0] {OPI=7'h13, OP=7'h33, LUI=7'h37, BR=7'h63, JAL=7'h6f, LD=7'h03, ST=7'h23} opc_e;
 typedef struct packed {logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; opc_e op;} r_t;
 typedef union packed {logic [31:0] raw; r_t r;} ins_u;
 function automatic logic [31:0] immI(logic [31:0] i); return {{20{i[31]}}, i[31:20]}; endfunction
 function automatic logic signed [31:0] immB(input logic [31:0] i); immB = $signed({i[31], i[7], i[30:25], i[11:8], 1'b0}); endfunction
endpackage
module rv import rvp::*; (input clk, input rst_n, input we, input [5:0] wa, input [31:0] wd, output logic [31:0] pc, output logic [31:0] dbg, input [4:0] dbga, output logic trap);
  logic [31:0] im [64], dm [64], x [31:1]; ins_u i; logic [31:0] a, b, r, npc; logic wb, lt; 
  assign i.raw = im[pc[7:2]];
  always_comb begin
    a = i.r.rs1 == 0 ? '0 : x[i.r.rs1]; b = i.r.rs2 == 0 ? '0 : x[i.r.rs2]; npc = pc + 4; r = '0; wb = 0; trap = 0; lt = 0;
    case (i.r.op)
      OPI, OP: begin automatic logic [31:0] c = i.r.op == OP ? b : immI(i.raw); wb = 1;
        unique case (i.r.f3) 0: r = (i.r.op == OP && i.r.f7[5]) ? a - c : a + c; 1: r = a << c[4:0]; 2: r = 32'($signed(a) < $signed(c)); 3: r = {31'b0, a < c}; 4: r = a ^ c; 5: r = i.r.f7[5] ? $unsigned($signed(a) >>> c[4:0]) : a >> c[4:0]; 6: r = a | c; 7: r = a & c; endcase end
      LUI: {wb, r} = {1'b1, i.raw[31:12], 12'h0};
      JAL: begin wb = 1; r = npc; npc = pc + 32'($signed({i.raw[31], i.raw[19:12], i.raw[20], i.raw[30:21], 1'b0})); end
      BR: begin case (i.r.f3[2:1]) 2'b00: lt = a == b; 2'b10: lt = $signed(a) < $signed(b); 2'b11: lt = a < b; default: trap = 1; endcase if (lt ^ i.r.f3[0]) npc = pc + immB(i.raw); end
      LD: begin automatic logic [31:0] ad = a + immI(i.raw); automatic logic [31:0] w = dm[ad[7:2]] >> {ad[1:0], 3'b0}; wb = 1; case (i.r.f3) 3'b000: r = {{24{w[7]}}, w[7:0]}; 3'b001: r = 32'(signed'(w[15:0])); 3'b010: r = w; 3'b100: r = w[7:0]; 3'b101: r = w[15:0]; default: begin wb = 0; trap = 1; end endcase end
      ST: ;
      default: trap = 1;
    endcase
  end
  wire [31:0] sa = a + {{20{i.raw[31]}}, i.r.f7, i.r.rd};
  always_ff @(posedge clk) begin if (we) im[wa] <= wd; if (wb && i.r.rd != 0) x[i.r.rd] <= r;
    if (i.r.op == ST) for (int k = 0; k < 4; k++) if (i.r.f3 == 2 || (i.r.f3 == 1 && k[1] == sa[1]) || (i.r.f3 == 0 && k == sa[1:0])) dm[sa[7:2]][8*k +: 8] <= b[8*(i.r.f3 == 2 ? k : i.r.f3 == 1 ? k % 2 : 0) +: 8]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) pc <= 0; else if (!trap) pc <= npc;
  assign dbg = dbga == 0 ? 0 : x[dbga];
endmodule
