module lfcase_404710264(input clk, input logic [1:0] e = 2'd3, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (e) q <= a; endmodule
module mdcase_404710264(input clk, input logic [1:0] m, input [7:0] a, output logic [7:0] q, p); logic [1:0] v; assign v = a; lfcase_404710264 u(.clk(clk), .e(m), .a(a), .q(q)); lfcase_404710264 u2(.clk(clk), .e(v), .a(a), .q(p)); endmodule
module case_404710264(input clk, input g, input [7:0] a, output [7:0] o0, output [7:0] o1, output [7:0] o2, output [7:0] o3);
logic [1:0] r0; always_ff @(posedge clk) r0 <= a; logic [1:0] r1; always_ff @(posedge clk) if (a[0]) r1 <= a >> 2; logic [1:0] w0; assign w0 = a >> 1; logic [1:0] l0; always_latch if (g) l0 = a;
logic [7:0] q0, p0; lfcase_404710264 i0(.clk(clk), .a(a), .q(q0)); assign p0 = 0;
logic [7:0] q1, p1; mdcase_404710264 i1(.clk(clk), .a(a), .q(q1), .p(p1));
assign o0 = q0; assign o1 = p0; assign o2 = q1; assign o3 = p1;
endmodule
