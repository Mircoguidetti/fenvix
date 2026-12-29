// combinational pipeline stages: unpacked array written by generate, sat add chain with signed
module v3(input clk,input signed [3:0][7:0] a,output logic signed [7:0] y); logic signed [7:0] t[5]; assign t[0]='0; for(genvar i=0;i<4;i++) begin logic signed [8:0] s; assign s=t[i]+$signed(a[i]); always_comb t[i+1]=s>127?8'sd127:s<-128?-8'sd128:s[7:0]; end always_ff @(posedge clk) y<=t[4]; endmodule
