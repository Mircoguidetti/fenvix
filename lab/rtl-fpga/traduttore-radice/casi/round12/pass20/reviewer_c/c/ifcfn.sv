interface bus(input clk); logic [7:0] d; logic v; modport m(output d, v); modport s(input d, v); function automatic logic par(); return ^d; endfunction endinterface
module src(bus.m b, input [7:0] a); assign b.d = a; assign b.v = a[0]; endmodule
module t_ifcfn(input clk, input [7:0] a, output logic [7:0] o); bus b(clk); src s(b, a); always_ff @(posedge clk) if (b.v) o <= b.d + b.par(); endmodule
