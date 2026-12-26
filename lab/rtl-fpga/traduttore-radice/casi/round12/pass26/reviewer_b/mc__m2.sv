//C clk=2
module sb(input clk, input [7:0] a, output logic [7:0] q, output [7:0] z); /*verilator no_inline_module*/ logic [7:0] t; always_ff @(posedge clk) begin t <= a; q <= t + a; end assign z = t ^ a; endmodule
module m2(input clk, input [7:0] a, output [7:0] q, z, w); wire [7:0] k; sb u0(clk, a, q, k); sb u1(clk, k, w, z); endmodule
