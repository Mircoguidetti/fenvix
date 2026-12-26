// t - clk=2
module t(input clk, input [7:0] d, output [7:0] q, output [7:0] e); ff #(.W(8),.R(1)) u0(.clk,.d(d),.q(q)); ff #(8) u1(.clk,.d(d+8'd1),.q(e)); endmodule
module ff #(parameter W=1, R=0)(input clk, input [W-1:0] d, output reg [W-1:0] q); specify (clk=>q)=1; endspecify generate if(R) begin: g reg [W-1:0] x; always @(posedge clk) x<=d; always @(posedge clk) q<=x; end else always @(posedge clk) q<=d; endgenerate endmodule
