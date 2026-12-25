module c701000098 #(parameter R=2, C=8)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = ~x; acc = x;
    if (en[0]) for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[R-1-i][j] = m[j%R][i%C] ^ m[i][(j+1)%C]; acc = acc + C'(m[i]); end
    if (en[1]) for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin m[i][j] = m[i][(j+1)%C] ^ x[j]; acc = acc | C'(m[i]); end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
