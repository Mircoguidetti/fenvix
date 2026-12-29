interface bus; logic [7:0] d; logic v; modport m(output d,v); modport s(input d,v); endinterface
module p(input logic clk, input logic [7:0] x, bus.m b); always_ff @(posedge clk) begin b.d<=x; b.v<=|x; end endmodule
module s(bus.s b, output logic [8:0] y); assign y={b.v,b.d}; endmodule
module j5(input logic clk, input logic [3:0][7:0] x, output logic [3:0][8:0] y); bus b[4](); p pp[3:0](.clk,.x(x),.b(b)); s ss[3:0](.b(b),.y(y)); endmodule
