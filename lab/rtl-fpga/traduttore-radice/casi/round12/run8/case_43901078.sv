//C clk=2@0
module case_43901078(input clk, input rn,input [1:0] a,b,c,input [2:0] we,input [11:0] d,e,output [3:0] x0,output [11:0] y0,y1,yq,output [1:0] za);
 logic [11:0] m[0:2];
 logic [1:0] ra,rb; logic [11:0] q0; always_ff @(posedge clk) begin ra<=a; rb<=b+ra; end
 initial for(int i=0;i<3;i++) m[i]=i*37+5;
 always @(negedge clk) begin if(we[0]) m[b] <= 12'(m[c]); else if(we[1]) m[rb] <= 12'(m[a]); q0 <= m[ra]; end
 always @(negedge clk) begin if(we[0]) m[c] <= 12'(d+a); end
 always @(posedge clk) begin for(int i=0;i<1;i++) if(we[i%3]) m[2][i*8+:8] <= d[(i*8)%8+:8]; if(we[0]) m[ra][5:0] <= 6'(q0); end
 assign x0=ra^rb;
 assign y0=m[b];
 assign y1=m[a];
 assign yq=q0; assign za=rb;
endmodule
