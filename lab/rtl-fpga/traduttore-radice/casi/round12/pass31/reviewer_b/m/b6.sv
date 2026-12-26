module b6(input clk, input rst_n, input hs_i, vs_i, output logic hs, vs, de, output logic [9:0] x, y, output logic [11:0] rgb); localparam HA=640,HF=16,HS=96,HB=48,HT=HA+HF+HS+HB, VA=480,VF=10,VS=2,VB=33,VT=VA+VF+VS+VB;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin x<=0; y<=0; end else if(x==HT-1) begin x<=0; y<= y==VT-1 ? 0 : y+1; end else x<=x+1;
 assign hs=~(x>=HA+HF && x<HA+HF+HS)^hs_i, vs=~(y>=VA+VF && y<VA+VF+VS)^vs_i, de=x<HA&&y<VA; assign rgb = de ? {x[7:4],y[7:4],x[3:0]^y[3:0]} : 12'h0; endmodule
