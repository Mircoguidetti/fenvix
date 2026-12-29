// fp32 -> int8, int -> fp32, float compare, minmax
module x3(input clk,input [31:0] a,b,output logic [7:0] i,output logic [31:0] f,output logic lt,output logic [31:0] mx,output logic nan);
 function automatic logic flt(input [31:0] a,b); if((&a[30:23]&&a[22:0]!=0)||(&b[30:23]&&b[22:0]!=0)) return 0; if(a[31]!=b[31]) return a[31]&&(a[30:0]|b[30:0])!=0; return a[31]? a[30:0]>b[30:0]:a[30:0]<b[30:0]; endfunction
 logic [7:0] e; logic [31:0] m; logic signed [9:0] sh; logic [31:0] v; logic s; logic [4:0] lz; logic [31:0] ab,nm; logic [24:0] rd;
 always_comb begin e=a[30:23]; s=a[31]; m={8'b0,|e,a[22:0]}; sh=10'(e)-10'sd150; v= sh>=0?(sh>7?32'hffffffff:m<<sh):(sh<-31?0:m>>-sh); ab=b[31]?-b:b; lz=0; for(int j=0;j<32;j++) if(ab[j]) lz=5'(31-j); nm=ab<<lz; rd={1'b0,nm[31:8]}+(nm[7]&(nm[8]|(|nm[6:0]))); end
 always_ff @(posedge clk) begin i<= s?(v>128?8'h80:-v[7:0]):(v>127?8'h7f:v[7:0]); f<= ab==0?0:{b[31],8'(158-lz+rd[24]),rd[24]?rd[23:1]:rd[22:0]}; lt<=flt(a,b); mx<=flt(a,b)?b:a; nan<=&a[30:23]&&|a[22:0]; end
endmodule
