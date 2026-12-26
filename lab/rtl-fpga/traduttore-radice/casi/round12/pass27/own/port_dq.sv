module sx #(parameter K=1)(input logic ck, input logic [7:0] e = 8'(K*3), output logic [7:0] q); always_ff @(posedge ck) q <= e + q; endmodule
module sa(input logic ck, input logic [7:0] e [2] = '{8'd5,8'd6}, output logic [7:0] q); always_ff @(posedge ck) q <= e[0] + e[1]; endmodule
module sc(input logic ck, input logic [7:0] e = 8'd9, output wire [7:0] q); logic [7:0] r; always_comb r = e ^ 8'h11; assign q = r; endmodule
module dq1(input clk, input rst_n, input [7:0] a, output [7:0] o, p, output logic [7:0] f, g); always_ff @(posedge clk) if (a[0]) f <= a; always_ff @(posedge clk) if (a[1:0]==3) g <= a;
 sx #(4) u(.ck(clk), .e(f), .q(o)); sx #(5) v(.ck(clk), .e(g), .q(p)); endmodule
module dq2(input clk, input rst_n, input [7:0] a, output [15:0] o, output [15:0] f); logic [7:0] r [2]; assign f = {r[0], r[1]};
 for (genvar i=0;i<2;i++) begin : z always_ff @(posedge clk) if (a[i]) r[i] <= a; sx #(4) u(.ck(clk), .e(r[i]), .q(o[i*8+:8])); end endmodule
module dq3(input clk, input rst_n, input [7:0] a, output [7:0] o, output [15:0] f); logic [7:0] r [2]; assign f = {r[0], r[1]};
 always_ff @(posedge clk) if (a[0]) r[a[1]] <= a; sa u(.ck(clk), .e(r), .q(o)); endmodule
module dq4(input clk, input rst_n, input [7:0] a, output [7:0] o, output logic [7:0] f = 8'd77); always_ff @(posedge clk) if (a[0]) f <= a; sc u(.ck(clk), .e(f), .q(o)); endmodule
module dq5(input clk, input rst_n, input [7:0] a, output [7:0] o, output logic [7:0] f); always_ff @(posedge clk) if (a[0]) f <= a; sc u(.ck(clk), .e(f), .q(o)); initial f = 8'd3; endmodule
module dq6(input clk, input rst_n, input [7:0] a, output [7:0] o, output logic [7:0] f); always_latch if (clk & a[0]) f = a; sc u(.ck(clk), .e(f), .q(o)); endmodule
module dq7(input clk, input rst_n, input [7:0] a, output [15:0] o, output logic [7:0] f); always_ff @(posedge clk) if (a[0]) f <= a; sc u[1:0](.ck(clk), .e(f), .q(o)); endmodule
module dq8(input clk, input rst_n, input [7:0] a, output [7:0] o, output logic [7:0] f); always_ff @(posedge clk or negedge rst_n) if (!rst_n) f<=0; else if (a[0]) f <= a; sc u(.ck(clk), .e(f), .q(o)); endmodule
module dq9(input clk, input rst_n, input [7:0] a, output [7:0] o, output [7:0] f); struct packed {logic [7:0] x, y;} s; assign f=s.x; always_ff @(posedge clk) if (a[0]) s.x <= a; sc u(.ck(clk), .e(s.x), .q(o)); endmodule
interface ib(input logic [7:0] e = 8'd9); endinterface
module dqa(input clk, input rst_n, input [7:0] a, output [7:0] o, output logic [7:0] f); always_ff @(posedge clk) if (a[0]) f <= a; ib i(.e(f)); assign o = i.e; endmodule
module sd(input logic ck, input logic [7:0] e = 8'd9, output logic [7:0] q); always_ff @(posedge ck) q <= q + e; endmodule
module dqb(input clk, input rst_n, input [7:0] a, output [7:0] o, output logic [7:0] f); logic [7:0] n; always_comb n = f + 1; always_ff @(posedge clk) f <= n; sd u(.ck(clk), .e(n), .q(o)); endmodule
module dqc(input clk, input rst_n, input [7:0] a, output [7:0] o, output [7:0] f); wire [7:0] n = 8'd4; assign f = n; sd u(.ck(clk), .e(n), .q(o)); endmodule
module dqd(input clk, input rst_n, input [7:0] a, output [7:0] o, output [7:0] f); logic [7:0] n; always @(posedge clk) n = n + 1; assign f = n; sd u(.ck(clk), .e(n), .q(o)); sd v(clk, , ); endmodule
