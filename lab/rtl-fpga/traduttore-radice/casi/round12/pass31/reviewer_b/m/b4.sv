module b4(input clk, input rst_n, input [7:0] d, input v, output logic [9:0] sum, output logic [7:0] med, output logic [7:0] mn); logic [7:0] w[5]; 
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) foreach(w[i]) w[i]<=8'h80; else if(v) begin w[0]<=d; for(int i=1;i<5;i++) w[i]<=w[i-1]; end
 always_comb begin logic [7:0] s[5]; logic [7:0] t; s=w; for(int i=0;i<4;i++) for(int j=0;j<4-i;j++) if(s[j]>s[j+1]) begin t=s[j]; s[j]=s[j+1]; s[j+1]=t; end med=s[2]; mn=s[0]; sum='0; foreach(s[k]) if(k!=0&&k!=4) sum+=10'(s[k]); end endmodule
