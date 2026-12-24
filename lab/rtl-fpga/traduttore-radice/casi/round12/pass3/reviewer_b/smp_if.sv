module smp_if(input clk,input a,input [2:0] n,input [7:0] d,output reg [7:0] q);reg [2:0] i;always @(posedge clk) if($sampled(d[0])) begin i=n; while(i<5) begin q[i]<=d[i]; i=i+1; end end endmodule
