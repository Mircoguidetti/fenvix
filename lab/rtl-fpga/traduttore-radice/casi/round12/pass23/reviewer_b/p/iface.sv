interface bus(input clk); logic [7:0] d; logic v; modport m(output d,v); modport s(input d,v); function automatic logic [7:0] g(); return d^{8{v}}; endfunction endinterface
module dr(bus.m p, input [7:0] x); assign p.d=x; assign p.v=x[0]; endmodule
module rd(bus.s p, output [7:0] o); assign o=p.d+p.v; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
bus bs[2](clk); wire [7:0] o0,o1; dr d0(bs[0],a); dr d1(bs[1],b); rd r0(bs[0],o0); rd r1(bs[1],o1); assign y={o0,o1}; assign r={8'(a+a[0]),8'(b+b[0])};

endmodule
