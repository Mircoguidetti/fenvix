module addtree #(parameter N=64)(input logic clk,rst, input logic en, input logic signed [N-1:0][7:0] a,w, output logic signed [31:0] acc, output logic signed [7:0] q, input logic [4:0] sh, input logic signed [7:0] zp);
 logic signed [31:0] t [2*N]; 
 for (genvar i=0;i<N;i++) assign t[N+i]=$signed(a[i])*$signed(w[i]);
 for (genvar i=1;i<N;i++) assign t[i]=t[2*i]+t[2*i+1];
 assign t[0]=0;
 always_ff @(posedge clk) if (rst) acc<=0; else if (en) acc<=acc+t[1];
 logic signed [63:0] m; assign m = (64'(acc)*64'sd1073741824 + (64'sd1<<(sh+29)))>>>(sh+30); logic signed [63:0] z; assign z=m+zp;
 always_ff @(posedge clk) q <= z>127?127:z<-128?-128:z[7:0];
endmodule
