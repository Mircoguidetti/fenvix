module c701000130 #(parameter R=2, C=8)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    for (int i=0;i<R;i++) m[i] = ~x; acc = x;
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin if (en[(i+j)%R]) m[(i+j)%R][j] = d[j] ^ m[j%R][i%C]; if (d[j] & en[(i+j)%R]) continue; end
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin m[a%R][j] = x[(j+3)%C] ^ m[i][j]; end
    m[0] = acc;
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
