//@ wi_comb_twice - clk=2
module wi_comb_twice(input clk, input [7:0] a, b, output logic [7:0] x, y); wire [7:0] w = x + 1; always_comb begin x = a; y = w; x = b; end endmodule
//@ wi_star_twice - clk=2
module wi_star_twice(input clk, input [7:0] a, b, output logic [7:0] y, z); logic [7:0] x; wire [7:0] w = ~x; always @* begin x = a; y = w ^ b; x = b; end assign z = x; endmodule
//@ wi_comb_if - clk=2
module wi_comb_if(input clk, input [7:0] a, b, input c, output logic [7:0] y, z); logic [7:0] x; wire [7:0] w = {x[3:0], x[7:4]}; always_comb begin x = a; if (c) y = w; else y = b; if (b[0]) x = x + b; end assign z = x; endmodule
//@ wi_edge_blocking - clk=2
module wi_edge_blocking(input clk, input [7:0] a, output logic [7:0] q, x); wire [7:0] w = x + 1; always @(posedge clk) begin x = a; q <= w; end endmodule
//@ wi_edge_blocking_two - clk=2
module wi_edge_blocking_two(input clk, input [7:0] a, output logic [7:0] q, x); wire [7:0] w = x; wire [7:0] v = w ^ a; always @(posedge clk) begin x = a + x; q <= v; end endmodule
//@ wi_edge_bits - clk=2
module wi_edge_bits(input clk, input [7:0] a, output logic [7:0] q, x); wire [3:0] w = x[7:4]; always @(posedge clk) begin x[3:0] = a[3:0]; q <= {w, x[3:0]}; x[7:4] = a[7:4]; end endmodule
//@ wi_edge_array - clk=2
module wi_edge_array(input clk, input [7:0] a, input [1:0] i, output logic [7:0] q); logic [7:0] m[4]; wire [7:0] w = m[i]; always @(posedge clk) begin m[a[1:0]] = a; q <= w; end endmodule
//@ wi_edge_two_blocks - clk=2
module wi_edge_two_blocks(input clk, input [7:0] a, output logic [7:0] q, r); logic [7:0] x; wire [7:0] w = x + r; always @(posedge clk) begin x = a; r <= w; end always @(posedge clk) q <= w; endmodule
//@ wi_edge_loop - clk=2
module wi_edge_loop(input clk, input [7:0] a, output logic [15:0] q); logic [7:0] x; wire [7:0] w = x * 3; always @(posedge clk) begin for (int i = 0; i < 4; i++) begin x = x + a; q[i * 4 +: 4] <= w[3:0]; end end endmodule
//@ wi_edge_function - clk=2
module wi_edge_function(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x; wire [7:0] w = x - 1; function [7:0] f(input [7:0] k); f = w ^ k; endfunction always @(posedge clk) begin x = a; q <= f(8'h55); end endmodule
//@ wi_edge_port - clk=2
module wip(input [7:0] x, output [7:0] y); assign y = x + 3; endmodule
module wi_edge_port(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x; wire [7:0] w; wip u(x, w); always @(posedge clk) begin x = a; q <= w; x = x ^ q; end endmodule
//@ wi_edge_comb_block - clk=2
module wi_edge_comb_block(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x, w; always_comb begin w = x; if (a[0]) w = x + 1; end always @(posedge clk) begin x = a; q <= w; end endmodule
//@ wi_latch - clk=2
module wi_latch(input clk, input e, input [7:0] a, output logic [7:0] q, r); logic [7:0] x; wire [7:0] w = x + 1; always_latch if (e) begin x = a; end always @(posedge clk) begin q <= w; r <= x; end endmodule
//@ wi_initial - clk=2
module wi_initial(input clk, input [7:0] a, output logic [7:0] q, r); logic [7:0] x = 5; wire [7:0] w = x + 1; initial begin q = 0; r = x; end always @(posedge clk) begin q <= w; x = x + a; r <= x; end endmodule
//@ wi_edge_clear - clk=2
module wi_edge_clear(input clk, input [7:0] a, input c, output logic [7:0] q, n); logic [7:0] x; wire z = x == 0; always @(posedge clk) begin if (c) x = 0; else x = x + a; n <= z ? 8'h1 : n + 1; if (z) q <= a; end endmodule
//@ wi_comb_chain - clk=2
module wi_comb_chain(input clk, input [7:0] a, b, output logic [7:0] y); logic [7:0] x, t; wire [7:0] w = x & 8'h7f; always_comb begin x = a; t = w; y = t + b; end endmodule
//@ wi_comb_read_before - clk=2
module wi_comb_read_before(input clk, input [7:0] a, b, output logic [7:0] y, x); wire [7:0] w = x + 1; always_comb begin y = w ^ b; x = a; end endmodule
//@ wi_comb_partial - clk=2
module wi_comb_partial(input clk, input [7:0] a, b, output logic [7:0] y, x); wire [3:0] w = x[3:0] + 4'd1; always_comb begin x[3:0] = a[3:0]; x[7:4] = w; y = {w, b[3:0]}; end endmodule
//@ wi_comb_partial_twice - clk=2
module wi_comb_partial_twice(input clk, input [7:0] a, b, output logic [7:0] y, x); wire [3:0] w = x[3:0] + 4'd1; always_comb begin x = b; x[7:4] = w; x[3:0] = a[3:0]; y = {w, b[3:0]}; end endmodule
