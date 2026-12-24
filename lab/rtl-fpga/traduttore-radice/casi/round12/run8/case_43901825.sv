//C clk=2@0
module case_43901825(input clk, input rn,input [2:0] a,b,c,input [2:0] we,input [69:0] d,e,output [3:0] x0,output [69:0] y0,y1,yq,output [2:0] za);
 logic [69:0] m[0:7];
 logic [2:0] ra,rb; logic [69:0] q0; always_ff @(posedge clk) begin ra<=a; rb<=b+ra; end
 initial for(int i=0;i<8;i++) m[i]=i*37+5;
 always @(posedge clk) begin if(we[1]) m[c] <= 70'(m[{a[0],b[0]}]); if(we[1]) m[(a+1)] <= 70'(d); q0 <= m[(a^b)]; end
 always @(posedge clk) begin if(we[0]) m[{a[0],b[0]}] <= 70'(m[{a[0],b[0]}]); if(we[2]) m[b][34:0] <= 35'(m[c]); end
 always @(negedge clk) begin for(int i=0;i<8;i++) if(we[i%3]) m[(a+1)][i*8+:8] <= d[(i*8)%8+:8]; for(int i=0;i<8;i++) if(we[i%3]) m[c][i*8+:8] <= d[(i*8)%8+:8]; end
 logic [3:0] n0; wire k=m[2][0]; always @(posedge k) n0<=n0+a+1; assign x0=n0;
 assign y0=m[{a[0],b[0]}];
 assign y1=m[2];
 assign yq=q0; assign za=rb;
endmodule
