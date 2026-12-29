interface bus(input clk); logic [7:0] d; logic v; function logic [7:0] g(); return v ? d : 0; endfunction modport m(output d, v); modport s(input d, v, import g); endinterface
module p(input clk, input [7:0] a, bus.m b); always_ff @(posedge clk) begin b.d <= a; b.v <= ^a; end endmodule
module c(bus.s b, output [7:0] y); assign y = b.g(); endmodule
module t(input clk, input [7:0] a, output [7:0] y); bus b(clk); p u(clk, a, b); c v(b, y); endmodule
