// radix 4 booth, wallace, non restoring divider iterative with signed operands
module v14(input logic clk, rst, st, sg, input logic [15:0] a, b, output logic [31:0] p, output logic [15:0] q, r, output logic done, output logic [31:0] pc);
  always_comb begin automatic logic signed [31:0] s = 0; automatic logic [18:0] y = {{2{sg & b[15]}}, b, 1'b0}; automatic logic signed [17:0] x = {{2{sg & a[15]}}, a};
    for (int i=0;i<9;i++) unique casez (y[2*i +: 3]) 3'b000, 3'b111: ; 3'b0?1, 3'b010: if (y[2*i+:3] != 3'b011) s += 32'(x) <<< (2*i); else s += 32'(x) <<< (2*i+1); 3'b100: s -= 32'(x) <<< (2*i+1); default: s -= 32'(x) <<< (2*i); endcase pc = s; end
  logic [4:0] n; logic [32:0] rq; logic [15:0] d; logic sq, sr; wire [16:0] t = rq[31:15] - {1'b0, d};
  always_ff @(posedge clk) begin p <= sg ? $signed(a) * $signed(b) : a * b; done <= 0; if (rst) n <= 0; else if (st && n == 0) begin n <= 17; rq <= 33'(sg && a[15] ? -a : a); d <= sg && b[15] ? -b : b; sq <= sg & (a[15] ^ b[15]) & |b; sr <= sg & a[15]; end
    else if (n > 1) begin n <= n - 1'd1; rq <= t[16] ? rq << 1 : {t, rq[14:0], 1'b1}; end else if (n == 1) begin n <= 0; done <= 1; q <= sq ? -rq[15:0] : rq[15:0]; r <= sr ? -rq[31:16] : rq[31:16]; end end
endmodule
