//C clk=2@0,ck2=2@0
module case_43900428(input clk, input ck2, input rn,input [2:0] a,b,c,input [2:0] we,input [11:0] d,e,output [3:0] x0,output [11:0] y0,y1,yq,output [2:0] za);
 logic [11:0] m[0:4];
 logic [2:0] ra,rb; logic [11:0] q0; always_ff @(posedge clk) begin ra<=a; rb<=b+ra; end
 always @(negedge clk) begin if(we[2]) m[{a[0],b[0]}] <= 12'(q0); q0 <= m[rb]; end
 always @(negedge clk) begin if(we[0]) m[rb] <= 12'(d); end
 always @(posedge clk) begin for(int i=0;i<1;i++) if(we[i%3]) m[rb][i*8+:8] <= d[(i*8)%8+:8]; if(we[1]) m[b] <= 12'(d); end
 assign x0=ra^rb;
 assign y0=m[{a[0],b[0]}];
 assign y1=m[c];
 assign yq=q0; assign za=rb;
endmodule
