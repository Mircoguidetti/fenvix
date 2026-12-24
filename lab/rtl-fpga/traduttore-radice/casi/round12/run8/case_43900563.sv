//C clk=2@0
module case_43900563(input clk, input rn,input [2:0] a,b,c,input [2:0] we,input [69:0] d,e,output [3:0] x0,output [69:0] y0,y1,yq,output [2:0] za);
 logic [69:0] m[0:7];
 logic [2:0] ra,rb; logic [69:0] q0; always_ff @(posedge clk) begin ra<=a; rb<=b+ra; end
 always_ff @(negedge clk or negedge rn) if(!rn) for(int i=0;i<8;i++) m[i] <= 0; else begin if(we[1]) m[rb][34:0] <= 35'(d); if(we[1]) m[(a+1)] <= 70'(m[{a[0],b[0]}]); end
 always @(posedge clk) q0 <= m[b];
 always @(posedge clk) begin if(we[0]) m[(a^b)] <= 70'(d+a); else if(we[1]) m[ra] <= 70'(q0); end
 always @(posedge clk) begin if(we[1]) m[{a[0],b[0]}] <= 70'(d); end
 assign x0=ra^rb;
 assign y0=m[(a+3)];
 assign y1=m[7];
 assign yq=q0; assign za=rb;
endmodule
