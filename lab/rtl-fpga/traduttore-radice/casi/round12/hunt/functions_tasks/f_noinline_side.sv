module f_noinline_side(input clk, input [7:0] a, output logic [7:0] o, output logic [7:0] g);
  task automatic upd(input [7:0] x, inout [7:0] s, output [7:0] y); /*verilator no_inline_task*/ s = s + x; y = s ^ x; endtask
  always_ff @(posedge clk) begin automatic logic [7:0] u, v; upd(a, g, o); if (o[0]) begin upd(o, g, u); upd(8'd1, g, v); o = u + v; end end
endmodule
