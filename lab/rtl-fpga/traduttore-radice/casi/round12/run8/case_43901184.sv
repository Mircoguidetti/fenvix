//C clk=2@0
module case_43901184(input clk, input rn,input [3:0] a,b,c,input [2:0] we,input [11:0] d,e,output [3:0] x0,output [11:0] y0,y1,yq,output [3:0] za);
 logic [11:0] m[0:15];
 logic [3:0] ra,rb; logic [11:0] q0; always_ff @(posedge clk) begin ra<=a; rb<=b+ra; end
 initial begin m[0]=1; m[15]='1; end
 always @(negedge clk) begin if(we[0]) m[ra] <= 12'(q0); q0 <= m[rb]; end
 always @(posedge clk) begin for(int i=0;i<1;i++) if(we[i%3]) m[(a^b)][i*8+:8] <= d[(i*8)%8+:8]; end
 always @(negedge clk) begin if(we[2]) m[{a[0],b[0]}] <= 12'(q0); if(we[1]) m[b] <= 12'(m[{a[0],b[0]}]); end
 assign x0=ra^rb;
 assign y0=m[ra];
 assign y1=m[{a[0],b[0]}];
 assign yq=q0; assign za=rb;
endmodule
