// pipeline with valid/ready stalls, generate stages, shift register arrays, bypass network
module f4 #(S=4)(input clk,rst,input iv,output ir,input [15:0] id,output ov,input or_,output [15:0] od,input [1:0] ra,output logic [15:0] by);
 logic [S:0] v,r; logic [15:0] d[S+1]; assign v[0]=iv; assign ir=r[0]; assign r[S]=or_; assign ov=v[S]; assign od=d[S];
 logic vv[S]; logic [15:0] dd[S]; assign d[0]=id;
 for(genvar i=0;i<S;i++) begin assign r[i]=!vv[i]||r[i+1]; assign v[i+1]=vv[i]; assign d[i+1]=dd[i]; always_ff @(posedge clk) if(rst) vv[i]<=0; else if(r[i]) begin vv[i]<=v[i]; if(v[i]) dd[i]<=d[i]*16'(i+3)+{d[i][3:0],d[i][15:4]}; end end
 always_comb begin by='0; for(int i=S-1;i>=0;i--) if(vv[i]&&dd[i][1:0]==ra) by=dd[i]; end
endmodule
