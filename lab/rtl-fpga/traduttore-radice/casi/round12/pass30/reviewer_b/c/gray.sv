// t - clk=2
module gcnt #(parameter W=4, parameter [W-1:0] INIT={W{1'b0}})(input clk,rst_n,en,up, output [W-1:0] g, output reg [W-1:0] b);
 assign g=b^(b>>1); always @(posedge clk or negedge rst_n) if(!rst_n) b<=INIT; else if(en) b<=up?b+1'b1:b-1'b1; endmodule
module t(input clk,rst_n,input [2:0] en,input up, output [3:0] g0, output [6:0] g1, output [11:0] g2, output [22:0] bb);
 wire [3:0] b0; wire [6:0] b1; wire [11:0] b2; gcnt u0(clk,rst_n,en[0],up,g0,b0); gcnt #(7,7'h55) u1(.clk(clk),.rst_n(rst_n),.en(en[1]&(&b0)),.up(up),.g(g1),.b(b1)); gcnt u2(.clk(clk),.rst_n(rst_n),.en(en[2]),.up(~up),.g(g2),.b(b2)); defparam u2.W=12, u2.INIT=12'habc; assign bb={b0,b1,b2}; endmodule
