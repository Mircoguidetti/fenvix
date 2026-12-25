interface bus #(parameter W=8) (input clk); logic v, r; logic [W-1:0] d; modport m(output v,d, input r); modport s(input v,d, output r); function automatic logic hs(); return v & r; endfunction endinterface
module src(bus.m b, input clk, input [7:0] x, input g); always_ff @(posedge clk) begin b.v <= g; if (!b.v || b.r) b.d <= x; end endmodule
module dst(bus.s b, input clk, input rdy, output logic [7:0] y); assign b.r = rdy & b.v; always_ff @(posedge clk) if (b.hs()) y <= y + b.d; endmodule
module t(input clk, input [7:0] x, input g, input [2:0] rdy, output [7:0] y [3]); bus #(8) b[3](.clk); for (genvar i=0;i<3;i++) begin src s(.b(b[i]), .clk, .x(x+8'(i)), .g); dst d(.b(b[i]), .clk, .rdy(rdy[i]), .y(y[i])); end endmodule
