module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_en(input clk, input [7:0] a, output logic ok);
  typedef enum logic [2:0] {A = 1, B, C = 5, D} E; E s; always_ff @(posedge clk) case (s) A: s <= B; B: s <= C; C: s <= a[0] ? D : A; D: s <= E'(a[2:0]); default: s <= s.first; endcase
  logic [2:0] r; always_ff @(posedge clk) case (r) 1: r <= 2; 2: r <= 5; 5: r <= a[0] ? 6 : 1; 6: r <= a[2:0]; default: r <= 1; endcase
  assign ok = s == r && s.num == 4;
endmodule
