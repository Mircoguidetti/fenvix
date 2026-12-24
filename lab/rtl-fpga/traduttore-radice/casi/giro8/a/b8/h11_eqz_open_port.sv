module c(input clk, input en, input [3:0] a, output reg [3:0] y); wire e = (en === 1'bz) | en; always @(posedge clk) if (e) y <= a; endmodule
module h11_eqz_open_port(input clk, input en, input [3:0] a, output [3:0] q, r); c u(clk, en, a, q); c v(.clk(clk), .en(1'b0), .a(a), .y(r)); endmodule
