module c701000095 #(parameter R=3, C=70)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_comb begin
    for (int i=0;i<R;i++) m[i] = d; acc = x;
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin if (d[j] & en[i]) m[i][(j+i)%C] = ^x ^ x[(i+j)%C]; end
    m[0] = d;
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[(i+j)%R][j] = m[(i+1)%R][j] ^ x[(i+j)%C]; acc = acc + C'(m[(i+1)%R]); end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[2];
endmodule
