module c701000190 #(parameter R=2, C=8)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    acc = d;
    m[0] = x ^ acc;
    for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin m[i][j] = d[j] ^ ~x[j]; end
    if (x[0]) for (int j=0;j<C;j++) for (int i=0;i<R;i++) begin m[R-1-i][j] = d[j] ^ x[(j+i)%C] ^ m[j%R][i%C]; end
    s = acc;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
