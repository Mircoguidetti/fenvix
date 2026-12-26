module sub #(parameter N=4, K=2)(input clk, input [3:0] i, input d, output logic [N-1:0] v);
  always_ff @(posedge clk) v[i + K] <= d;
endmodule
module p1(input clk, input [3:0] i, input d, output [3:0] a, output [7:0] b, output [15:0] c);
  sub u(clk,i,d,a); sub #(8,1) w(clk,i,d,b); sub #(16,0) z(clk,i,d,c);
endmodule
