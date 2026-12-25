module c701000109 #(parameter R=2, C=33)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    acc = d;
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin if (d[j]) m[i][j] = m[(i+1)%R][j] ^ m[(i+1)%R][j]; end
    if (en[1]) for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin m[(i+j)%R][j] = ^x ^ d[j]; end
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin if (en[(i+j)%R]) m[a%R][j] = ^m[i] ^ ^x; acc = acc ^ C'(m[(i+1)%R]); end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
