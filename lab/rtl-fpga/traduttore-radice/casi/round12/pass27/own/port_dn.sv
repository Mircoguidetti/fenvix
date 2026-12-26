module sb(input logic ck, input logic [7:0] d = 8'd223, input logic e = 1'b1, output logic [7:0] q); always_ff @(posedge ck) if (e) q <= d + q; endmodule
module md(input logic ck, input logic [7:0] d, input logic e, output logic [7:0] q); sb u(.ck(ck),.d(d),.e(e),.q(q)); endmodule
module dn1(input clk, input rst_n, input [7:0] a, output [7:0] o, output logic f); 
 always_ff @(posedge clk) if (a[0]) f <= a[1];
 md u(.ck(clk), .d(a), .e(f), .q(o)); endmodule
module mo(input logic ck, input [7:0] a, output logic f);  always_ff @(posedge ck) if (a[0]) f <= a[1]; endmodule
module dn2(input clk, input rst_n, input [7:0] a, output [7:0] o); wire f; mo m(clk,a,f);
 md u(.ck(clk), .d(a), .e(f), .q(o)); endmodule
