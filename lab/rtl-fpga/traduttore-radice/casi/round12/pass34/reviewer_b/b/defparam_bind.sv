module chk(input logic clk, input logic [3:0] v, output logic [3:0] mx); always_ff @(posedge clk) if (v > mx) mx <= v; endmodule
module c #(parameter W=4, parameter [W-1:0] INC=1)(input clk, input en, output reg [W-1:0] q); always @(posedge clk) if (en) q <= q + INC; endmodule
module t(input clk, en, output [3:0] a, output [6:0] b, output [3:0] m);
 c u0(clk,en,a); c u1(.clk(clk),.en(en),.q(b)); defparam u1.W=7; defparam u1.INC=7'd5; bind c chk k(.clk(clk),.v(q),.mx()); assign m = u0.k.mx;
endmodule
