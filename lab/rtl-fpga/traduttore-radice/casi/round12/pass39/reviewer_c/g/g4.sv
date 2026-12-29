// split inside instances, 2 copies with different params, through hierarchical read
module c4 #(parameter N=3)(input clk, input [7:0] d, output [7:0] q); logic [7:0] h [N+1]; assign h[0]=d; for (genvar i=0;i<N;i++) always_ff @(posedge clk) h[i+1]<=h[i]*8'(N); assign q=h[N]; endmodule
module g4(input clk, input [7:0] d, output [7:0] q, output [7:0] t); wire [7:0] m; c4 #(3) a(clk,d,m); c4 #(5) b(clk,m,q); assign t=a.h[1]^b.h[0]^b.h[4]; endmodule
