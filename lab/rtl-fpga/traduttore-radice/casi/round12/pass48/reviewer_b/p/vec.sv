`ifndef N
`define N 16
`endif
// vector unit: N lanes of 32 bits, with 8/16/32 bit elements, mask, saturation, reductions
module t #(parameter N=`N)(input logic clk, rst_n, input logic v, input logic [3:0] op, input logic [1:0] sew, input logic sg, input logic [N*4-1:0] mask, input logic [N*32-1:0] a, b, output logic [N*32-1:0] y, output logic [31:0] red, output logic [N*4-1:0] cmp);
  logic [N*32-1:0] r; logic [N*4-1:0] c;
  function automatic logic [32:0] alu(input logic [3:0] op, input logic [31:0] a, b, input logic sg, input int w);
    logic signed [32:0] x, z; logic signed [33:0] s; logic signed [65:0] m; x = sg ? 33'($signed(a << (32-w)) >>> (32-w)) : 33'((a << (32-w)) >> (32-w)); z = sg ? 33'($signed(b << (32-w)) >>> (32-w)) : 33'((b << (32-w)) >> (32-w));
    alu = '0; case (op) 0: alu = x+z; 1: alu = x-z; 2: begin m = x*z; alu[31:0] = m[31:0]; end 3: begin m = x*z; alu[31:0] = 32'(m >>> w); end 4: alu = x<z ? x : z; 5: alu = x>z ? x : z; 6: alu = {x==z, 32'h0}; 7: alu = {x<z, 32'h0};
      8: begin s = x + z; if (sg) alu = s > (34'sd1 <<< (w-1))-1 ? 33'((34'sd1 <<< (w-1))-1) : s < -(34'sd1 <<< (w-1)) ? 33'(-(34'sd1 <<< (w-1))) : 33'(s); else alu = s > (34'sd1 <<< w)-1 ? 33'((34'sd1 <<< w)-1) : 33'(s); end
      9: alu = x << (z & (w-1)); 10: alu = x >>> (z & (w-1)); 11: alu = x & z; 12: alu = x | z; 13: alu = x ^ z; default: alu = z; endcase alu[31:0] = alu[31:0] & (32'hffffffff >> (32-w)); endfunction
  always_comb begin r = a; c = '0; case (sew)
     0: for (int i=0;i<N*4;i++) if (mask[i]) {c[i], r[i*8 +: 8]} = {alu(op, {24'h0,a[i*8 +: 8]}, {24'h0,b[i*8 +: 8]}, sg, 8)} >> 0;
     1: for (int i=0;i<N*2;i++) if (mask[i]) begin automatic logic [32:0] q = alu(op, {16'h0,a[i*16 +: 16]}, {16'h0,b[i*16 +: 16]}, sg, 16); r[i*16 +: 16] = q[15:0]; c[i] = q[32]; end
     default: for (int i=0;i<N;i++) if (mask[i]) begin automatic logic [32:0] q = alu(op, a[i*32 +: 32], b[i*32 +: 32], sg, 32); r[i*32 +: 32] = q[31:0]; c[i] = q[32]; end endcase end
  logic [31:0] acc; always_comb begin acc = '0; for (int i=0;i<N;i++) acc += r[i*32 +: 32]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin y <= '0; red <= '0; cmp <= '0; end else if (v) begin y <= r; red <= acc; cmp <= c; end
endmodule
