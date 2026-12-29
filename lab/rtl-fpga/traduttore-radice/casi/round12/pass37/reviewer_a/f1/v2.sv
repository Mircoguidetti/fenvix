module v2(input logic [3:0][7:0] x, output logic [7:0] m);
 logic [6:0][7:0] t; for (genvar k=0;k<4;k++) assign t[3+k]=x[k];
 for (genvar k=0;k<3;k++) always_comb if (t[2*k+1]>=t[2*k+2]) t[k]=t[2*k+1]; else t[k]=t[2*k+2];
 assign m=t[0];
endmodule
