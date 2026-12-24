module c #(parameter R = 4'h3)(input clk, input rst_n, input [3:0] d, output reg [3:0] q); always @(posedge clk, negedge rst_n) if (~rst_n) q <= R; else q <= q ^ d; endmodule
module b25_async_param_rst(input clk, input r, input [3:0] d, output [3:0] q, output [3:0] p);
c #(9) u(clk, ~r, d, q); c v(.rst_n(r), .*, .q(p));
endmodule
