// long vectors: 1024 bit shift register, rotate, find-first over 256, thermometer
module d2(input clk,input [7:0] k,input [1023:0] d,input ld,output logic [1023:0] s,output logic [255:0] th,output logic [7:0] ff,output logic any,output logic [255:0] rot);
 always_ff @(posedge clk) if(ld) s<=d; else s<={s[1015:0],s[1023:1016]^k};
 always_comb begin for(int i=0;i<256;i++) th[i]=i<k; any=0; ff=0; for(int i=255;i>=0;i--) if(s[i]) begin ff=8'(i); any=1; end rot=(s[255:0]<<k)|(s[255:0]>>(9'd256-k)); end
endmodule
