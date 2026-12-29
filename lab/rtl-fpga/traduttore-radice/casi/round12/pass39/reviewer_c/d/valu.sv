// vector lane array with multi-precision multiply (4x8,2x16,1x32), instance arrays
module mulp(input [1:0] m, input sg, input [31:0] a,b, output logic [63:0] p);
 logic signed [16:0] pp [4][4]; logic signed [8:0] x [4], y [4];
 always_comb begin
  for (int i=0;i<4;i++) begin logic top; top = m==0 || (m==1 && i[0]) || i==3; x[i]={sg&top&a[i*8+7],a[i*8+:8]}; y[i]={sg&top&b[i*8+7],b[i*8+:8]}; end
  for (int i=0;i<4;i++) for (int j=0;j<4;j++) pp[i][j]=17'(x[i]*y[j]);
  p='0; case(m) 2'd0: for (int i=0;i<4;i++) p[i*16+:16]=pp[i][i][15:0];
   2'd1: for (int i=0;i<2;i++) for (int j=0;j<2;j++) for (int k=0;k<2;k++) p[i*32+:32]+=32'(pp[2*i+j][2*i+k])<<(8*(j+k));
   default: for (int j=0;j<4;j++) for (int k=0;k<4;k++) p+=64'(pp[j][k])<<(8*(j+k)); endcase end
endmodule
module valu #(parameter L=2)(input clk, input [1:0] m, input sg, input [L-1:0][31:0] a,b, output logic [L-1:0][63:0] p);
 logic [L-1:0][63:0] w; mulp u[L-1:0](.m,.sg,.a,.b,.p(w)); always_ff @(posedge clk) p<=w;
endmodule
