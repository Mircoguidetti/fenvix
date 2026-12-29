module v4(input logic [3:0][7:0] x, output logic [7:0] m);
 logic [7:0] t[7]; assign t[3]=x[0]; assign t[4]=x[1]; assign t[5]=x[2]; assign t[6]=x[3];
 always_comb if (t[1]>=t[2]) t[0]=t[1]; else t[0]=t[2];
 always_comb if (t[3]>=t[4]) t[1]=t[3]; else t[1]=t[4];
 always_comb if (t[5]>=t[6]) t[2]=t[5]; else t[2]=t[6];
 assign m=t[0];
endmodule
