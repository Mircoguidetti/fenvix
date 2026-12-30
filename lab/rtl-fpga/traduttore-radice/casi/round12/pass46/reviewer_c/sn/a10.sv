interface a10i #(parameter N = 2) (input logic clk); typedef struct packed { logic [7:0] d; logic l; } b_t; logic [N-1:0] v, r; b_t [N-1:0] b; modport m(output v, b, input r, clk); modport s(input v, b, clk, output r); endinterface
module a10p (a10i.m o, input logic [7:0] d); always_ff @(posedge o.clk) begin o.v <= {d[0], d[1]}; o.b[0] <= '{d: d, l: &d[3:0]}; o.b[1].d <= ~d; o.b[1].l <= o.r[1]; end endmodule
module a10c (a10i.s i, output logic [8:0] y); assign i.r = {2{~i.v[0]}} | 2'b01; always_ff @(posedge i.clk) if (i.v[1] & i.r[1]) y <= i.b[1]; else if (i.v[0]) y <= {i.b[0].l, i.b[0].d}; endmodule
module a10 (input logic clk, input logic [7:0] d, output logic [8:0] y); a10i #(2) bus (.clk); a10p p (.o(bus.m), .d); a10c c (.i(bus.s), .y); endmodule
