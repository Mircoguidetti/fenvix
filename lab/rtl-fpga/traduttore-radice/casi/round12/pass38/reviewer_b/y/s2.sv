module sub(input clk, rst, v, input [7:0] a, output logic [7:0] o); /*verilator no_inline_module*/ always_ff @(posedge clk) if (rst) o <= 0; else if (v) o <= o + a; endmodule
module s2(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
sub u0(.clk, .rst, .v, .a(a), .o(q)); sub u1(.clk, .rst, .v(e), .a(b), .o(r[7:0])); sub u2(.clk, .rst, .v(32'(x) * y == 32'h9c41), .a(q), .o(r[15:8]));
endmodule
