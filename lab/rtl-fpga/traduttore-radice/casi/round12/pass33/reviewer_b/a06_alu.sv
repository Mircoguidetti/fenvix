module t #(parameter W = 24)(input clk, input signed [W-1:0] a, b, input [3:0] op, input [4:0] sh, output logic signed [W-1:0] y, output logic v, c, z, n, output logic signed [2*W-1:0] acc, output logic signed [15:0] sat);
  typedef enum logic [3:0] {ADD, SUB, AND_, OR_, XOR_, SLL, SRL, SRA, SLT, SLTU, MIN, MAX, ABS, MULH, DIV, REM} op_e;
  logic signed [2*W-1:0] m; logic [W:0] s; op_e o; assign o = op_e'(op);
  always_comb begin
    m = a * b; s = {1'b0, a} + {1'b0, o == SUB ? ~b : b} + (o == SUB); c = s[W]; v = 0;
    unique case (o)
      ADD: begin y = s[W-1:0]; v = a[W-1] == b[W-1] && y[W-1] != a[W-1]; end
      SUB: begin y = s[W-1:0]; v = a[W-1] != b[W-1] && y[W-1] != a[W-1]; end
      AND_: y = a & b; OR_: y = a | b; XOR_: y = a ^ b;
      SLL: y = a << sh; SRL: y = a >> sh; SRA: y = a >>> sh;
      SLT: y = W'(a < b); SLTU: y = W'($unsigned(a) < $unsigned(b));
      MIN: y = a < b ? a : b; MAX: y = a > b ? a : b; ABS: y = a < 0 ? -a : a;
      MULH: y = m[2*W-1 -: W]; DIV: y = b == 0 ? '1 : a / b; REM: y = b == 0 ? a : a % b;
    endcase
    z = y == 0; n = y[W-1];
  end
  localparam signed [W-1:0] HI = 32767, LO = -32768;
  always_ff @(posedge clk) begin acc <= acc + m; sat <= y > HI ? 16'sh7fff : y < LO ? 16'sh8000 : y[15:0]; end
endmodule
