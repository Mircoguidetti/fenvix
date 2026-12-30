// vector unit: 512 bit registers, masks, widening mac, reductions, permute, int8/16 modes, saturation
module h3(input clk, rst_n, input v, input [2:0] op, input sew, input [1:0] vd, vs1, vs2, input [15:0] mk, input [127:0] ld, output logic [127:0] rs, output logic signed [31:0] red, output logic sat);
 logic [3:0][127:0] r; logic [127:0] a, b, w; logic sw; logic signed [31:0] rn;
 function automatic logic signed [7:0] s8(input logic signed [16:0] x, output logic s); s = x>127 || x < -128; return x>127 ? 8'sd127 : x < -128 ? -8'sd128 : 8'(x); endfunction
 always_comb begin a=r[vs1]; b=r[vs2]; w='0; sw=0; rn=0;
  if (!sew) for (int i=0;i<16;i++) begin logic signed [7:0] x,y; logic t; x=a[i*8+:8]; y=b[i*8+:8]; t=0;
    case (op) 0: w[i*8+:8]=x+y; 1: w[i*8+:8]=s8(17'(x)+17'(y),t); 2: w[i*8+:8]=s8((x*y)>>>7,t); 3: w[i*8+:8]=x>y?x:y; 4: w[i*8+:8]=a[y[3:0]*8+:8]; 5: w[i*8+:8]=x>>>y[2:0]; 6: begin w[i*8+:8]=x; rn+=x*y; end default: w[i*8+:8]=ld[i*8+:8]; endcase
    if (!mk[i]) w[i*8+:8]=r[vd][i*8+:8]; else sw|=t; end
  else for (int i=0;i<8;i++) begin automatic logic signed [15:0] x=a[i*16+:16], y=b[i*16+:16]; case (op) 0,1: w[i*16+:16]=x-y; 2: w[i*16+:16]=16'((32'(x)*y)>>>15); 3: w[i*16+:16]=x<y?x:y; 4: w[i*16+:16]={a[i*8+:8],b[i*8+:8]}; 5: w[i*16+:16]=$unsigned(x)>>y[3:0]; 6: begin rn=rn+x*y; w[i*16+:16]=y; end default: w[i*16+:16]=ld[(7-i)*16+:16]; endcase
    for (int k=0;k<2;k++) if (!mk[2*i+k]) w[i*16+k*8+:8]=r[vd][(2*i+k)*8+:8]; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r<='0; rs<='0; red<='0; sat<=0; end else begin if (v) begin r[vd]<=w; sat<=sat|sw; if (op==6) red<=red+rn; end rs<=r[vs1]; end
endmodule
