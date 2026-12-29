module lfc_i_port_3(input clk, input logic [3:0] e = 4'd14, input [7:0] a, output logic [7:0] q); assign q = e ? a : 8'd1; endmodule
module mdc_i_port_3(input clk, input logic [3:0] m, input [7:0] a, output logic [7:0] q, p); logic [3:0] v; always_ff @(posedge clk) v <= a; lfc_i_port_3 u(.clk(clk), .e(m ^ v), .a(a), .q(q)); lfc_i_port_3 u2(.clk(clk), .e(v), .a(a), .q(p)); endmodule
module c_i_port_3(input clk, input g, input [7:0] a, output [7:0] o0, output [7:0] o1, output [7:0] o2, output [7:0] o3);
logic [3:0] r0; always_ff @(posedge clk) r0 <= a; logic [3:0] r1; always_ff @(posedge clk) if (a[0]) r1 <= a >> 2; logic [3:0] w0; assign w0 = a >> 1; logic [3:0] l0; always_latch if (g) l0 = a;
logic [7:0] q0, p0; mdc_i_port_3 i0(.clk(clk), .a(a), .q(q0), .p(p0));
logic [7:0] q1, p1; mdc_i_port_3 i1(.clk(clk), .m(~r1), .a(a), .q(q1), .p(p1));
assign o0 = q0; assign o1 = p0; assign o2 = q1; assign o3 = p1;
endmodule
