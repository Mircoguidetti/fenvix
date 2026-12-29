// 64-lane fp16-ish compare/max/reduction, shifts by variable per lane, 1024b
module t5 #(parameter L=64)(input clk, input [L-1:0][15:0] a,b, input [L-1:0][3:0] sh, input [2:0] op, input [L-1:0] m, output logic [L-1:0][15:0] y, output logic [15:0] mx, output logic [21:0] su);
 function automatic logic lt(input logic [15:0] x,z); if (x[15]!=z[15]) return x[15]&&|{x[14:0],z[14:0]}; return x[15]? x[14:0]>z[14:0]:x[14:0]<z[14:0]; endfunction
 always_ff @(posedge clk) for (int i=0;i<L;i++) if (m[i]) unique case (op) 0:y[i]<=lt(a[i],b[i])?a[i]:b[i]; 1:y[i]<=lt(a[i],b[i])?b[i]:a[i]; 2:y[i]<=a[i]<<sh[i]; 3:y[i]<=$signed(a[i])>>>sh[i]; 4:y[i]<=(a[i]>>sh[i])|(a[i]<<(5'd16-sh[i])); 5:y[i]<={a[i][15]^b[i][15],a[i][14:0]}; 6:y[i]<=a[i]+b[i]; default:y[i]<=a[i]*b[i]; endcase
 always_comb begin mx=16'hfc00; su='0; for (int i=0;i<L;i++) if (m[i]) begin if (lt(mx,a[i])) mx=a[i]; su+=22'(a[i]); end end
endmodule
