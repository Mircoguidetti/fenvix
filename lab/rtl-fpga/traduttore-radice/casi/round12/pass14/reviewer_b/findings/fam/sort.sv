module t_sort(input clk,input [7:0][7:0] d,output logic [7:0][7:0] q);
always_ff @(posedge clk) begin automatic logic [7:0][7:0] x=d; for(int i=0;i<8;i++) for(int j=0;j<8-1-i;j++) if (x[j]>x[j+1]) {x[j],x[j+1]}={x[j+1],x[j]}; q<=x; end
endmodule
