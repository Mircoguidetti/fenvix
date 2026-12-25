module c701000102 #(parameter R=2, C=33)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_comb begin
    for (int i=0;i<R;i++) m[i] = d; acc = x;
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[a%R][j] = ^x ^ d[j] ^ x[(j+i)%C]; if (1'b1 & (b > j)) break; end
    if (x[0]) for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin if (1'b1) m[R-1-i][j] = m[a%R][j] ^ d[j]; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
