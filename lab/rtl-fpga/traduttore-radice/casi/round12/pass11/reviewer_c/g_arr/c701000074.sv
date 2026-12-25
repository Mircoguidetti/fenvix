module c701000074 #(parameter R=2, C=8)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    acc = d;
    for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin if ((b > j)) m[(i+j)%R][j] = ~x[j] ^ x[j]; end
    m[0] = x ^ acc;
    if (en[0]) for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin if (x[j]) m[i][j] = x[(j+3)%C] ^ m[(i+1)%R][j]; end
    for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin m[R-1-i][j] = en[i] ^ d[j] ^ x[(j+i)%C]; acc = acc + C'(m[a%R]); end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  always_ff @(posedge clk) t <= m[a%R] ^ m[0];
endmodule
