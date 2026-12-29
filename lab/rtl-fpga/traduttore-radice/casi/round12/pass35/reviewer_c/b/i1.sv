interface bus(input clk); logic [3:0] d; logic v; modport s(input d, v), m(output d, v); function logic par(); return ^d; endfunction endinterface
module src(bus.m b, input [3:0] a); always_ff @(posedge b.clk) begin b.d <= a; b.v <= a[0]; end endmodule
module snk(bus.s b, output logic [3:0] q); always_ff @(posedge b.clk) if (b.v) q <= q + b.d; endmodule
module t(input clk, input [3:0] a, output [3:0] q[2]); bus b[2](clk); for (genvar i=0;i<2;i++) begin src s(b[i], a ^ i); snk k(b[i], q[i]); end endmodule
