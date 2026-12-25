module c701000125 #(parameter R=2, C=8)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    acc = d;
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[i][j] = m[j%R][i%C] ^ x[(j+3)%C]; if ((a == i) & 1'b1) break; end
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[R-1-i][j] = ^x ^ m[(i+1)%R][j]; end
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin if ((a == i)) m[i][C-1-j] = m[j%R][i%C] ^ m[(i+1)%R][j]; acc = acc ^ C'(m[a%R]); end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  always_ff @(posedge clk) t <= m[a%R] ^ m[0];
endmodule
