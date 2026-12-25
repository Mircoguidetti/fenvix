module c701000112 #(parameter R=3, C=70)(input clk, input [C-1:0] x, d, input [R-1:0] en, input [2:0] a, input [3:0] b, output [R*C-1:0] o, output logic [C-1:0] s, output logic [C-1:0] t);
  logic [C-1:0] m [R]; logic [C-1:0] acc;
  always_ff @(posedge clk) begin
    
    for (int i=0;i<R;i++) for (int j=0;j<C;j++) begin if (1'b1) m[a%R][j] <= x[j] ^ d[j] ^ x[(j+i)%C]; end
    if (x[0]) for (int i=R-1;i>=0;i--) for (int j=C-1;j>=0;j--) begin if (en[i]) m[(i+j)%R][j] <= ~x[j] ^ ~x[j]; end
    if (en[0]) for (int i=0;i<R;i++) for (int j=0;j<C;j+=2) begin if (en[(i+j)%R]) m[R-1-i][j] <= x[j] ^ en[i]; end
    s <= d;
  end
  assign o[0*C +: C] = m[0];
  assign o[1*C +: C] = m[1];
  assign o[2*C +: C] = m[2];
  always_ff @(posedge clk) t <= m[a%R] ^ m[1];
endmodule
