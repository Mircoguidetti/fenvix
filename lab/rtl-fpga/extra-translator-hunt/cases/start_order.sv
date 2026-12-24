//@ so_initial_wire - clk=2
module so_initial_wire(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x; wire [7:0] w = x + 1; initial begin x = 5; q = w; end always @(posedge clk) x <= x + a; endmodule
//@ so_initial_wire_decl - clk=2
module so_initial_wire_decl(input clk, input [7:0] a, output logic [7:0] q, x = 7); wire [7:0] w = x + 1; initial q = w; always @(posedge clk) x <= x + a; endmodule
//@ so_initial_two - clk=2
module so_initial_two(input clk, input [7:0] a, output logic [7:0] q, r); logic [7:0] x; initial x = 9; initial q = x; initial r = q; always @(posedge clk) x <= x + a; endmodule
//@ so_initial_two_reversed - clk=2
module so_initial_two_reversed(input clk, input [7:0] a, output logic [7:0] q, r); logic [7:0] x; initial r = q; initial q = x; initial x = 9; always @(posedge clk) x <= x + a; endmodule
//@ so_initial_input - clk=2
module so_initial_input(input clk, input [7:0] a, output logic [7:0] q); initial q = a + 1; always @(posedge clk) q <= q + a; endmodule
//@ so_initial_comb - clk=2
module so_initial_comb(input clk, input [7:0] a, output logic [7:0] q, y); logic [7:0] x; always_comb y = x ^ 8'hff; initial begin x = 3; q = y; end always @(posedge clk) begin x <= a; q <= q + y; end endmodule
//@ so_initial_function - clk=2
module so_initial_function(input clk, input [2:0] a, output logic [7:0] q); logic [7:0] m[8]; function [7:0] f(input [2:0] i); f = {i, 2'b10, i} ; endfunction initial for (int i = 0; i < 8; i++) m[i] = f(i) + (i > 0 ? m[i - 1] : 8'd1); always @(posedge clk) begin q <= m[a]; m[a] <= q; end endmodule
//@ so_decl_chain - clk=2
module so_decl_chain(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x = 3, y = x + 1, z = y * 2; always @(posedge clk) begin q <= z; z <= y; y <= x; x <= a; end endmodule
//@ so_decl_forward - clk=2
module so_decl_forward(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] y; logic [7:0] x = 3; initial y = x; always @(posedge clk) begin q <= y; y <= x; x <= a; end endmodule
//@ so_param_table - clk=2
module so_param_table(input clk, input [1:0] a, output logic [7:0] q); localparam logic [7:0] T[4] = '{8'h11, 8'h22, 8'h33, 8'h44}; logic [7:0] m[4] = T; always @(posedge clk) begin q <= m[a]; m[a] <= T[a ^ 1]; end endmodule
//@ so_static_local - clk=2
module so_static_local(input clk, input [7:0] a, output logic [7:0] q); always @(posedge clk) begin : p static logic [7:0] n = 8'h10; n = n + a; q <= n; end endmodule
//@ so_static_function - clk=2
module so_static_function(input clk, input [7:0] a, output logic [7:0] q, r); function static [7:0] f(input [7:0] k); static logic [7:0] n = 1; n = n + k; return n; endfunction always @(posedge clk) begin q <= f(a); r <= f(1); end endmodule
//@ so_edge_at_start - clk=2
module so_edge_at_start(input clk, input [7:0] a, output logic [7:0] q, r); logic p = 1; wire n = ~p; initial begin q = 0; r = 0; end always @(posedge p) q <= q + 1; always @(negedge n) r <= r + 1; always @(posedge clk) p <= a[0]; endmodule
//@ so_edge_initial_write - clk=2
module so_edge_initial_write(input clk, input [7:0] a, output logic [7:0] q); logic p; initial begin q = 1; p = 0; p = 1; end always @(posedge p) q <= q + 3; always @(posedge clk) p <= a[0]; endmodule
//@ so_latch_start - clk=2
module so_latch_start(input clk, input e, input [7:0] a, output logic [7:0] q); initial q = 8'h77; always_latch if (e) q = a; endmodule
//@ so_reset_start rst_n clk=2
module so_reset_start(input clk, rst_n, input [7:0] a, output logic [7:0] q); initial q = 8'h77; always @(posedge clk or negedge rst_n) if (!rst_n) q <= 8'h10; else q <= q + a; endmodule
//@ so_reset_inside - clk=2
module so_reset_inside(input clk, input [7:0] a, output logic [7:0] q); logic [2:0] n = 0; wire rst_n = n == 7; always @(posedge clk) if (n != 7) n <= n + 1; always @(posedge clk or negedge rst_n) if (!rst_n) q <= 8'h10; else q <= q + a; endmodule
//@ so_wire_decl_value - clk=2
module so_wire_decl_value(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x = a; always @(posedge clk) begin q <= x; x <= x + 1; end endmodule
//@ so_comb_no_input - clk=2
module so_comb_no_input(input clk, input [7:0] a, output logic [7:0] q, y); logic [7:0] x; always_comb x = 8'h42; always @* y = 8'h24; always @(posedge clk) q <= x + y + a; endmodule
