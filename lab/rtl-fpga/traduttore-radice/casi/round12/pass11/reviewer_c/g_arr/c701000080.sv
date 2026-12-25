module c701000080 #(parameter R=4, C=16)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    acc = d;
    if (x[0]) for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin m[i][(j+i)%C] = en[i] ^ ^x; end
    for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin if (x[j]) m[i][C-1-j] = ^m[i] ^ m[i][j]; else m[i][(j+i)%C] = x[j]; end
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin m[a%R][j] = m[(i+1)%R][j] ^ ^x; acc = acc + C'(m[i]); end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  assign o[3*C +: C] = m[3];
  always_ff @(posedge clk) t <= m[a%R] ^ m[0];
endmodule
