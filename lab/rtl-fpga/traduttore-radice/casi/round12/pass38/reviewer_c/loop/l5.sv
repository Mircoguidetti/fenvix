module cmpx #(parameter W=6)(input logic [W-1:0] a, b, output logic [W-1:0] lo, hi); assign {lo,hi} = a < b ? {a,b} : {b,a}; endmodule
module l5 #(parameter N=6, W=6)(input logic clk, input logic [N-1:0][W-1:0] a, output logic [N-1:0][W-1:0] y); logic [N:0][N-1:0][W-1:0] t; assign t[0] = a;
  for (genvar s=0;s<N;s++) begin for (genvar i=s%2;i<N-1;i+=2) cmpx u(t[s][i], t[s][i+1], t[s+1][i], t[s+1][i+1]); if (s%2) begin assign t[s+1][0] = t[s][0]; end if ((N-s%2)%2) assign t[s+1][N-1] = t[s][N-1]; end always_ff @(posedge clk) y <= t[N]; endmodule
