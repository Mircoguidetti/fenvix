module c701000034 #(parameter R=4, C=4)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    acc = d;
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin if ((b > j)) m[i][(j+i)%C] = m[i][(j+1)%C] ^ m[i][j]; else m[i][j] = ^x; if (x[j] & (a == i)) break; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  assign o[3*C +: C] = m[3];
  always_ff @(posedge clk) t <= m[a%R] ^ m[3];
endmodule
