//C t15 clk=2
// CGRA: N x N cells with small register file, decoded instruction, neighbours, context memory
package cg; typedef enum logic [3:0] {MV, ADDX, SUBX, MULX, MACX, SHLX, SHRX, ANDX, ORX, XORX, MINX, MAXX, SEL, LTX, EQX, NOPX} op_e; typedef struct packed { op_e op; logic [2:0] sa, sb; logic [1:0] ra, rb, rd; logic we; logic [7:0] im; } in_t; endpackage
module cell_ import cg::*; #(parameter W = 32)(input clk, rst_n, input in_t c, input logic cw, input logic [2:0] ca, pc, input run, input signed [W-1:0] n, e, s, w, output logic signed [W-1:0] o);
  in_t m [8]; in_t i; logic signed [W-1:0] rf [4], a, b, y; logic signed [2*W-1:0] p; assign i = m[pc]; always_ff @(posedge clk) if (cw) m[ca] <= c;
  function automatic logic signed [W-1:0] src(input logic [2:0] s_, input logic [1:0] r); case (s_) 0: return n; 1: return e; 2: return s; 3: return w; 4: return rf[r]; 5: return W'(signed'(i.im)); 6: return o; default: return '0; endcase endfunction
  always_comb begin a = src(i.sa, i.ra); b = src(i.sb, i.rb); p = a * b; case (i.op) MV: y = a; ADDX: y = a + b; SUBX: y = a - b; MULX: y = p[W-1:0]; MACX: y = o + p[W-1:0]; SHLX: y = a << b[4:0]; SHRX: y = a >>> b[4:0]; ANDX: y = a & b; ORX: y = a | b; XORX: y = a ^ b; MINX: y = a < b ? a : b; MAXX: y = a > b ? a : b; SEL: y = rf[3][0] ? a : b; LTX: y = W'(a < b); EQX: y = W'(a == b); default: y = o; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) o <= '0; else if (run) o <= y; always_ff @(posedge clk) if (run & i.we) rf[i.rd] <= y;
endmodule
module t15 import cg::*; #(parameter N = 8, W = 32)(input clk, rst_n, run, input in_t c, input logic [N*N-1:0] cw, input [2:0] ca, input signed [N-1:0][W-1:0] west, output logic signed [N-1:0][W-1:0] east);
  logic signed [W-1:0] o [N][N]; logic [2:0] pc; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pc <= 0; else if (run) pc <= pc + 1;
  for (genvar y = 0; y < N; y++) begin : r assign east[y] = o[y][N-1]; for (genvar x = 0; x < N; x++) begin : k cell_ #(W) u(.clk, .rst_n, .c, .cw(cw[y*N+x]), .ca, .pc, .run, .n(o[(y+N-1)%N][x]), .s(o[(y+1)%N][x]), .w(x == 0 ? west[y] : o[y][x == 0 ? 0 : x-1]), .e(x == N-1 ? '0 : o[y][x == N-1 ? 0 : x+1]), .o(o[y][x])); end end
endmodule
