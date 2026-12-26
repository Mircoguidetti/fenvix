module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(int n); f=0; for(int k=0;k<n;k++) begin int u; u=u+k; f=f*3+u; end endfunction localparam K=f(4); logic [2:0] q=4; always_ff @(posedge clk) q<=4; assign y=K; assign r=((0*3+1)*3+2)*3+3;

endmodule
