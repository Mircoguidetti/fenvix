module t(input clk,rst,input [3:0] m,input [3:0][7:0] x,output logic [3:0][7:0] q);
logic [7:0] w[4];
for(genvar i=0;i<4;i++) always_ff @(posedge clk) if(rst) w[i]<=0; else if(m[i]) w[2'(i)]<=x[i];
assign q={w[3],w[2],w[1],w[0]};
endmodule
