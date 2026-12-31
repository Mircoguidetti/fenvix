//C b03 clk=2
// vector unit: VLEN bits, element width 8/16/32, masks, saturating add, mul high, widening reduction
package v_pkg; typedef enum logic [3:0] {ADD, SUB, SADD, MUL, MULH, MIN, MAX, SLL, SRA, AND, XOR, MRG, SLT} op_e; typedef enum logic [1:0] {E8, E16, E32} sew_e; endpackage
module b03 import v_pkg::*; #(parameter int V = 4096)(input logic clk, input op_e op, input sew_e sew, input logic [V-1:0] a, b, c, input logic [V/8-1:0] vm, input logic ma, output logic [V-1:0] r, output logic [V/8-1:0] cmp, output logic signed [39:0] red);
  logic [V-1:0] n; logic [V/8-1:0] nc; logic signed [39:0] rd;
  function automatic logic [31:0] alu(input op_e o, input logic signed [31:0] x, y, z, input int w, input logic m);
    logic signed [63:0] p; logic signed [32:0] s; logic signed [31:0] hi, lo;
    p = x * y; hi = (32'sd1 <<< (w-1)) - 1; lo = -(32'sd1 <<< (w-1)); s = '0;
    unique case (o)
      ADD: alu = x + y; SUB: alu = x - y;
      SADD: begin s = x + y; if (w == 32) begin if (s[32] != s[31]) s = s[32] ? 33'(signed'(32'h8000_0000)) : 33'(signed'(32'h7fff_ffff)); end else if (s > hi) s = hi; else if (s < lo) s = lo; alu = s[31:0]; end
      MUL: alu = p[31:0]; MULH: alu = 32'(p >>> w);
      MIN: alu = x < y ? x : y; MAX: alu = x > y ? x : y;
      SLL: alu = x << (y & (w-1)); SRA: alu = x >>> (y & (w-1));
      AND: alu = x & y; XOR: alu = x ^ y; MRG: alu = m ? x : y; SLT: alu = 32'(x < y);
      default: alu = '0;
    endcase
    if (ma && !m) alu = z;
  endfunction
  always_comb begin
    n = '0; nc = '0; rd = '0;
    case (sew)
      E8: for (int i = 0; i < V/8; i++) begin n[8*i +: 8] = 8'(alu(op, 32'(signed'(a[8*i +: 8])), 32'(signed'(b[8*i +: 8])), 32'(signed'(c[8*i +: 8])), 8, vm[i])); nc[i] = signed'(a[8*i +: 8]) < signed'(b[8*i +: 8]); rd += 40'(signed'(n[8*i +: 8])); end
      E16: for (int i = 0; i < V/16; i++) begin n[16*i +: 16] = 16'(alu(op, 32'(signed'(a[16*i +: 16])), 32'(signed'(b[16*i +: 16])), 32'(signed'(c[16*i +: 16])), 16, vm[i])); nc[i] = signed'(a[16*i +: 16]) < signed'(b[16*i +: 16]); rd += 40'(signed'(n[16*i +: 16])); end
      E32: for (int i = 0; i < V/32; i++) begin n[32*i +: 32] = alu(op, a[32*i +: 32], b[32*i +: 32], c[32*i +: 32], 32, vm[i]); nc[i] = signed'(a[32*i +: 32]) < signed'(b[32*i +: 32]); rd += 40'(signed'(n[32*i +: 32])); end
      default: ;
    endcase
  end
  always_ff @(posedge clk) begin r <= n; cmp <= nc; red <= rd; end
endmodule
