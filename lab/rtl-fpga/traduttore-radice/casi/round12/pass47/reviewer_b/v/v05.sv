// small stack cpu, enum fsm, memories with $readmem-less init, blocking temporaries in always_ff
module v05(input logic clk, rst, input logic [7:0] in, input logic iv, output logic [7:0] out, output logic ov, output logic [4:0] pc, output logic [2:0] sp);
  typedef enum logic [3:0] {NOP, PUSH, ADD, SUB, MUL, DUP, SWAP, JZ, JMP, IN, OUT, SHR, LT, NOTI, DROP, HALT} op_e;
  typedef struct packed { op_e op; logic [7:0] imm; } ins_t;
  ins_t rom [32]; logic [7:0] st [8]; ins_t i;
  initial begin foreach (rom[k]) rom[k] = '{op: op_e'(4'(k*7+3)), imm: 8'(k*13)}; rom[0] = '{PUSH, 8'd5}; rom[1] = '{IN, 8'd0}; rom[2] = '{DUP, 8'd0}; rom[3] = '{MUL, 8'd0}; rom[4]='{OUT, 8'd0}; rom[31] = '{JMP, 8'd1}; end
  assign i = rom[pc];
  always_ff @(posedge clk) begin automatic logic [7:0] a, b, r; automatic logic [2:0] s; automatic logic w;
    ov <= 0; a = st[sp - 3'd1]; b = st[sp - 3'd2]; r = 'x; s = sp; w = 0;
    if (rst) begin pc <= 0; sp <= 0; out <= 0; end
    else begin pc <= pc + 1;
      case (i.op)
        PUSH: begin r = i.imm; s++; w = 1; end
        ADD, SUB, MUL, LT: begin s--; w = 1; r = i.op == ADD ? a + b : i.op == SUB ? b - a : i.op == MUL ? a * b : 8'(b < a); end
        DUP: begin s = s + 1; r = a; w = 1; end
        SWAP: begin st[sp - 3'd2] <= a; r = b; w = 1; end
        JZ: begin s -= 1; if (a == 0) pc <= i.imm[4:0]; end
        JMP: pc <= i.imm[4:0];
        IN: if (iv) begin s++; r = in; w = 1; end else pc <= pc;
        OUT: begin out <= a; ov <= 1; s--; end
        SHR: begin r = $signed(a) >>> i.imm[2:0]; w = 1; end
        NOTI: begin r = ~a; w = 1; end
        DROP: s--;
        HALT: pc <= 1;
        default: ;
      endcase
      if (w) st[s - 3'd1] <= r; sp <= s; end end
endmodule
