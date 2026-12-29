// sliding window conv: line buffers, shift window, padding mux, kernel coefs in unpacked param
module o1 #(parameter int W=8,parameter logic signed [3:0] K[3][3]='{'{1,2,1},'{0,0,0},'{-1,-2,-1}})(input clk,rst,input v,input [7:0] p,output logic signed [11:0] o,output logic ov);
 logic [7:0] lb[2][W]; logic [2:0] x; logic [3:0] y; logic [7:0] w[3][3]; logic v1;
 always_ff @(posedge clk) if(rst) begin x<=0; y<=0; v1<=0; end else begin v1<=v&&y>=2&&x>=2; if(v) begin x<=x==W-1?0:x+1; if(x==W-1) y<=y==W-1?0:y+1; lb[0][x]<=p; lb[1][x]<=lb[0][x]; for(int i=0;i<3;i++) for(int j=0;j<2;j++) w[i][j]<=w[i][j+1]; w[2][2]<=p; w[1][2]<=lb[0][x]; w[0][2]<=lb[1][x]; end end
 always_comb begin o='0; for(int i=0;i<3;i++) for(int j=0;j<3;j++) o+=12'($signed({1'b0,w[i][j]})*K[i][j]); end assign ov=v1;
endmodule
