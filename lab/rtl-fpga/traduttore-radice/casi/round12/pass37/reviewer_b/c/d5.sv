// watchdogs, lfsr, crc32 parallel, functions with loops, gray
module d5(input clk,rn,input [31:0] d,input en,output logic [31:0] crc,output logic [15:0] l,output logic to);
 function automatic [31:0] nx(input [31:0] c,input [31:0] d); nx=c; for(int i=31;i>=0;i--) nx={nx[30:0],1'b0}^((nx[31]^d[i])?32'h04C11DB7:32'h0); endfunction
 logic [9:0] w; always_ff @(posedge clk or negedge rn) if(!rn) begin crc<='1; l<=16'hACE1; w<='0; to<=0; end else begin if(en) crc<=nx(crc,d); l<={l[14:0],l[15]^l[13]^l[12]^l[10]}; w<=en?0:w+1; to<=w==10'h3ff||to&~en; end
endmodule
