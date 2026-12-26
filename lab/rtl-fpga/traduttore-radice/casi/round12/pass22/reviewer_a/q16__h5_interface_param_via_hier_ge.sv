// h5 interface param via hier & generate
interface i_t #(parameter int W = 4)(); logic [W-1:0] d; modport m(input d); endinterface
module c(i_t.m p, output [7:0] o); if (p.W > 5) begin assign o = p.d; end else begin assign o = ~p.d; end endmodule
module t(input [7:0] a, output [7:0] g, h, g1, h1); i_t #(7) i(); i_t j(); assign i.d = a; assign j.d = a; c u(i, g); c v(j, g1); assign h = a[6:0]; assign h1 = {4'hf, ~a[3:0]}; endmodule
