//C clk=2
interface bus_if(input logic clk); logic v, r; logic [7:0] d; modport m(output v, d, input r); modport s(input v, d, output r); endinterface
module prod(bus_if.m b, input clk, input rst_n, input go); always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin b.v <= 0; b.d <= 0; end else if (!b.v | b.r) begin b.v <= go; b.d <= b.d + 1; end endmodule
module cons(bus_if.s b, input clk, input rst_n, input rdy, output logic [7:0] sum); assign b.r = rdy; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sum <= 0; else if (b.v & b.r) sum <= sum + b.d; endmodule
module a_iface(input clk, input rst_n, input go, input rdy, output [7:0] sum); bus_if b(clk); prod p(b, clk, rst_n, go); cons c(b, clk, rst_n, rdy, sum); endmodule
