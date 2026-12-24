//@ wb_same - clk=2
module wb_same(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] w = x; always @(posedge clk) begin y <= w; x = x + s; end endmodule
//@ wb_no_wire - clk=2
module wb_no_wire(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; always @(posedge clk) begin y <= x + 1; x = x + s; end endmodule
//@ wb_both_blocking - clk=2
module wb_both_blocking(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] w = x + 1; always @(posedge clk) begin y = w; x = x + s; end endmodule
//@ wb_both_nonblocking - clk=2
module wb_both_nonblocking(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] w = x + 1; always @(posedge clk) begin y <= w; x <= x + s; end endmodule
//@ wb_guarded - clk=2
module wb_guarded(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] w = x + 1; always @(posedge clk) begin y <= w; if (s[0]) x = x + s; end endmodule
//@ wb_condition - clk=2
module wb_condition(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire full = x[3:0] == 4'hf; always @(posedge clk) begin if (full) y <= s; x = x + 1; end endmodule
//@ wb_same_if - clk=2
module wb_same_if(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] w = x + 1; always @(posedge clk) if (s[1]) begin y <= w; x = x + s; end endmodule
//@ wb_via_local - clk=2
module wb_via_local(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0, z; wire [7:0] w = x + 1; always @(posedge clk) begin z = w; x = x + s; y <= z; end endmodule
//@ wb_instance - clk=2
module wbi(input [7:0] i, output [7:0] o); assign o = i + 1; endmodule
module wb_instance(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] w; wbi u(x, w); always @(posedge clk) begin y <= w; x = x + s; end endmodule
//@ wb_memory_read - clk=2
module wb_memory_read(input clk, input we, input [2:0] ra, wa, input [7:0] d, output logic [7:0] q); logic [7:0] m[8]; wire [7:0] rd = m[ra]; always @(posedge clk) begin q <= rd; if (we) m[wa] = d; end endmodule
//@ wb_memory_no_wire - clk=2
module wb_memory_no_wire(input clk, input we, input [2:0] ra, wa, input [7:0] d, output logic [7:0] q); logic [7:0] m[8]; always @(posedge clk) begin q <= m[ra]; if (we) m[wa] = d; end endmodule
//@ wb_memory_pointer - clk=2
module wb_memory_pointer(input clk, input [7:0] d, output logic [7:0] q); logic [7:0] m[8]; logic [2:0] p = 0; wire [7:0] rd = m[p]; always @(posedge clk) begin q <= rd; m[p] <= d; p = p + 3; end endmodule
//@ wb_always_comb - clk=2
module wb_always_comb(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0, w; always_comb begin w = x; if (x[0]) w = ~x; end always @(posedge clk) begin y <= w; x = x + s; end endmodule
//@ wb_function - clk=2
module wb_function(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] w = x + 1; function [7:0] f(input [7:0] k); return k ^ w; endfunction always @(posedge clk) begin y <= f(s); x = x + s; end endmodule
//@ wb_shift - clk=2
module wb_shift(input clk, input d, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] n = {x[6:0], d}; always @(posedge clk) begin y <= x ^ n; x = n; end endmodule
//@ wb_next_state - clk=2
module wb_next_state(input clk, input go, output logic [1:0] s, output logic done); logic [1:0] n; always_comb case (s) 0: n = go ? 1 : 0; 1: n = 2; 2: n = 3; default: n = 0; endcase always @(posedge clk) begin done <= n == 3; s = n; end endmodule
//@ wb_two_regs - clk=2
module wb_two_regs(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0, z = 0; wire [7:0] w = x ^ z; always @(posedge clk) begin y <= w; x = x + s; z = z + 1; end endmodule
//@ wb_reset rst_n clk=2
module wb_reset(input clk, rst_n, input [7:0] s, output logic [7:0] y); logic [7:0] x; wire [7:0] w = x + 1; always @(posedge clk or negedge rst_n) if (!rst_n) begin x = 0; y <= 0; end else begin y <= w; x = x + s; end endmodule
//@ wb_loop - clk=2
module wb_loop(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [7:0] w = x + 1; always @(posedge clk) begin y <= w; for (int i = 0; i < 3; i++) x = x + s[i]; end endmodule
//@ wb_bits - clk=2
module wb_bits(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire [3:0] w = x[7:4]; always @(posedge clk) begin y[3:0] <= w; x[7:4] = s[7:4]; y[7:4] <= x[3:0]; x[3:0] = s[3:0]; end endmodule
