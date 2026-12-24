//C clk=2
interface hs #(parameter W = 4); logic v; logic [W-1:0] d; modport o(output v, d); modport i(input v, d); endinterface
module st #(parameter K = 1)(input clk, hs.i a, hs.o b); always_ff @(posedge clk) begin b.v <= a.v; if (a.v) b.d <= a.d + K; end endmodule
module f_ifarr(input clk, input v, input [3:0] d, output ov, output [3:0] od); hs #(4) h [0:3] (); assign h[0].v = v; assign h[0].d = d; genvar i; for (i = 0; i < 3; i++) begin : g st #(i + 1) u(clk, h[i], h[i+1]); end assign ov = h[3].v; assign od = h[3].d; endmodule
