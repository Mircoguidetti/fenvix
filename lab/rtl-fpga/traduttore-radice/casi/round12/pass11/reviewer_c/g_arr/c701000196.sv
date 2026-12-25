module c701000196 #(parameter R=2, C=33)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_comb begin
    for (int i=0;i<R;i++) m[i] = ~x; acc = x;
    for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin if (1'b1) m[(i+j)%R][j] = ^m[i] ^ x[(j+3)%C]; end
    if (x[0]) for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin if ((d[j] ^ en[i])) m[R-1-i][j] = m[(i+1)%R][j] ^ ~x[j]; end
    if (x[0]) for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin m[a%R][j] = m[j%R][i%C] ^ x[(i+j)%C]; if (d[j] & en[i] & (b > j)) break; end
    m[a%R] = acc;
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  always_ff @(posedge clk) t <= m[a%R] ^ m[0];
endmodule
