module c701000027 #(parameter R=3, C=70)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = (i == 1) ? d : x; acc = x;
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin if (1'b1) m[i][j] = x[j] ^ x[j]; end
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin m[a%R][j] = m[a%R][j] ^ m[(i+1)%R][j]; acc = acc ^ C'(m[a%R]); end
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[i][C-1-j] = m[(i+1)%R][j] ^ x[j]; end
    m[0] = acc;
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
