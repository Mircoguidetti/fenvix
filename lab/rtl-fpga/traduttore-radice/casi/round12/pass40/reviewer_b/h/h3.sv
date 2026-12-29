// two copies of a module with a chain, other parameters, one bit wired in the middle
module ch #(parameter N=8, B=3)(input clk, en, input d, input x, output [N-1:0] o); logic [N-1:0] c; assign c[0]=d; assign c[B]=x^c[B-1]; for (genvar i=1;i<N;i++) if (i!=B) always_ff @(posedge clk) if (en|o[i]) c[i]<=c[i-1]; assign o=c; endmodule
module h3(input clk, en, d, x, output [7:0] a, output [4:0] b, output logic [7:0] c); ch u(clk,en,d,x,a); ch #(5,1) v(clk,~en,x,d,b); always_ff @(negedge clk) c<=a^{3'b0,b}; endmodule
