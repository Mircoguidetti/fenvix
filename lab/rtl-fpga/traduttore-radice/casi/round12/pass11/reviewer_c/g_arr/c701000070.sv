module c701000070 #(parameter R=2, C=8)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    acc = d;
    if (x[0]) for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin m[R-1-i][j] = m[a%R][j] ^ d[j]; acc = acc + C'(m[i]); end
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin if (1'b1) m[(i+j)%R][j] = d[j] ^ x[(j+i)%C] ^ d[j]; else m[i][C-1-j] = m[(i+1)%R][j]; acc = acc | C'(m[a%R]); end
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin if (d[j]) m[i][(j+i)%C] = x[(j+3)%C] ^ ~x[j]; else m[R-1-i][j] = x[j]; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
