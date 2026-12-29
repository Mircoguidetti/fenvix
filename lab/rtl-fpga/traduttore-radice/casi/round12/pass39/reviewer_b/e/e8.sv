module csa #(parameter N=8,W=16)(input logic [N-1:0][W-1:0] x, output logic [W-1:0] s,c);
 if (N==2) begin assign s=x[0]; assign c=x[1]; end else begin localparam M=N/3, R=N%3, K=2*M+R; logic [K-1:0][W-1:0] y;
  for (genvar i=0;i<M;i++) begin assign y[2*i]=x[3*i]^x[3*i+1]^x[3*i+2]; assign y[2*i+1]=((x[3*i]&x[3*i+1])|(x[3*i]&x[3*i+2])|(x[3*i+1]&x[3*i+2]))<<1; end
  for (genvar i=0;i<R;i++) assign y[2*M+i]=x[3*M+i]; csa #(K,W) u(y,s,c); end endmodule
module t(input logic clk, input logic [7:0] a, b, input logic sg, output logic [15:0] p);
 logic [9:0][15:0] pp; for (genvar i=0;i<8;i++) assign pp[i] = i==7 ? ({16{b[i]}} & (sg ? -(16'(signed'(a))<<7) : 16'(a)<<7)) : ({16{b[i]}} & ((sg?16'(signed'(a)):16'(a))<<i)); assign pp[8]=0; assign pp[9]=0;
 logic [15:0] s,c; csa #(10,16) u(pp,s,c); always_ff @(posedge clk) p<=s+c; endmodule