module c701000096 #(parameter R=2, C=33)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_comb begin
    for (int i=0;i<R;i++) m[i] = d; acc = x;
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin m[i][(j+i)%C] = ~x[j] ^ x[(i+j)%C]; if (en[(i+j)%R] & (b > j)) break; acc = acc + C'(m[i]); end
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin m[(i+j)%R][j] = x[j] ^ x[j]; end
    m[a%R] = acc;
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin if (en[(i+j)%R]) m[i][(j+i)%C] = ~x[j] ^ x[(i+j)%C]; else m[i][(j+i)%C] = m[a%R][j]; if ((a == i) & en[i]) break; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  always_ff @(posedge clk) t <= m[a%R] ^ m[0];
endmodule
