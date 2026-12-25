module c701000133 #(parameter R=3, C=70)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_comb begin
    for (int i=0;i<R;i++) m[i] = '0; acc = x;
    if (en[1]) for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin if (1'b1) m[R-1-i][j] = x[(i+j)%C] ^ x[j]; else m[i][j] = m[i][j]; if (1'b1 & (d[j] ^ en[i])) break; end
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[R-1-i][j] = m[i][(j+1)%C] ^ d[j]; end
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin if ((a == i)) m[i][(j+i)%C] = m[j%R][i%C] ^ x[j]; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[0];
endmodule
