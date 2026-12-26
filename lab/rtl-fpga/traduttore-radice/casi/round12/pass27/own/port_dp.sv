module sub1(input logic ck, input logic [7:0] d = 8'd223, input logic e = 1'b1, output logic [7:0] q); always_ff @(posedge ck) if (e) q <= d + q; endmodule
module dp1(input clk, input rst_n, input [7:0] a, output [7:0] o, output logic f); 
 always_ff @(posedge clk) if (a[0]) f <= a[1];
 sub1 u(.ck(clk), .d(a), .e(f), .q(o)); endmodule
module dp2(input clk, input rst_n, input [7:0] a, output [7:0] o, output logic f); 
 always_ff @(posedge clk) if (a[0]) f <= a[1]; wire g = f;
 sub1 u(.ck(clk), .d(a), .e(g), .q(o)); endmodule
module dp3(input clk, input rst_n, input [7:0] a, output [7:0] o, output logic [1:0] f); 
 always_ff @(posedge clk) if (a[0]) f <= a[2:1];
 sub1 u(.ck(clk), .d(a), .e(f[0]), .q(o)); endmodule
module dp4(input clk, input rst_n, input [7:0] a, input e, output [7:0] o, output logic f); 
 assign f = e;
 sub1 u(.ck(clk), .d(a), .e(e), .q(o)); endmodule
module dp5(input clk, input rst_n, input [7:0] a, output [7:0] o, output logic f); 
 logic [7:0] m[2]; always_ff @(posedge clk) if (a[0]) m[a[1]] <= a; assign f=m[0][0];
 sub1 u(.ck(clk), .d(m[1]), .e(1'b1), .q(o)); endmodule
module sub6(input logic e = 1'b1, output o); assign o = e; endmodule
module dp6(input clk, input rst_n, input [7:0] a, output o, output f); wire g; 
 sub6 u(.e(g), .o(o)); assign f=g; endmodule
