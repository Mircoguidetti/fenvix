//C clk=2,clk2=6@2
module g6_110(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [7:0] o);
 reg [7:0] q1;
 always @(posedge clk2 iff (e[1] & sel)) if (sel) q1[2] <= {a, e[7:3]};
 always @(posedge clk iff (a[2] | a[2])) if (~d[0]) q1 <= ({a, e[7:3]} & {a, e[7:3]});
 always @(posedge clk iff ~en) if (e[1]) q1[1] <= q1[1] + ({a, e[7:3]} & e);
 assign o = {q1};
endmodule
