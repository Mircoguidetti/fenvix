// signed 32x32 Booth radix-4 with carry save rows, split for 2 of 16 or 4 of 8 bits, accumulate 72 bits
module f01 (input logic clk, rst_n, en, clr, input logic [1:0] md, input logic [31:0] a, b, output logic [63:0] p, output logic signed [71:0] acc, output logic ovf);
  typedef struct packed { logic neg, two, one; } bth_t;
  function automatic bth_t enc(logic [2:0] x); unique case (x) 3'b000, 3'b111: return '0; 3'b001, 3'b010: return '{0, 0, 1}; 3'b011: return '{0, 1, 0}; 3'b100: return '{1, 1, 0}; 3'b101, 3'b110: return '{1, 0, 1}; endcase endfunction
  logic [32:0] bx; bth_t e [16]; logic [63:0] r [17]; logic [63:0] full; assign bx = {b, 1'b0};
  for (genvar i = 0; i < 16; i++) begin : g
    logic signed [32:0] m; assign e[i] = enc(bx[2*i +: 3]); assign m = e[i].two ? {a, 1'b0} : e[i].one ? {a[31], a} : '0;
    assign r[i] = 64'(signed'(e[i].neg ? ~m : m)) << (2 * i);
  end
  always_comb begin r[16] = '0; for (int i = 0; i < 16; i++) r[16][2*i] = e[i].neg; end
  function automatic logic [127:0] csa(logic [63:0] x, y, z); return {((x & y) | (y & z) | (x & z)) << 1, x ^ y ^ z}; endfunction
  always_comb begin automatic logic [63:0] s, c; s = r[0]; c = r[1]; for (int i = 2; i < 17; i++) {c, s} = csa(s, c, r[i]); full = s + c; end
  logic [63:0] q; always_comb case (md)
    2'd0: q = full; 2'd1: for (int i = 0; i < 2; i++) q[32*i +: 32] = $signed(a[16*i +: 16]) * $signed(b[16*i +: 16]);
    default: for (int i = 0; i < 4; i++) q[16*i +: 16] = md[0] ? 16'(a[8*i +: 8]) * 16'(b[8*i +: 8]) : 16'($signed(a[8*i +: 8]) * $signed(b[8*i +: 8])); endcase
  logic signed [72:0] n; assign n = (clr ? 73'sd0 : 73'(acc)) + 73'($signed(p));
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin p <= 0; acc <= 0; ovf <= 0; end else if (en) begin p <= q; acc <= n[72] ^ n[71] ? {n[72], {71{~n[72]}}} : n[71:0]; ovf <= (ovf & ~clr) | (n[72] ^ n[71]); end
endmodule
