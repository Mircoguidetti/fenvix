module t(input clk, input [7:0] a, input [2:0] i, output logic [7:0] y1,e1,y2,e2);
wire signed [3:0] j = {1'b0,i} - 4'd3; 
always_comb begin y1=0; y1[j+:4]=a[3:0]; end
wire [10:0] w = {7'd0,a[3:0]}<<i; assign e1 = w[10:3];
always_comb begin y2=0; for (int k=0;k<4;k++) y2[j+k]=a[k]; end assign e2=w[10:3];
endmodule
