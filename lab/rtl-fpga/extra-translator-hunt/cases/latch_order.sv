//@ lo_shared_block - clk=2
module lo_shared_block(input clk, input e, f, input [7:0] a, d, output logic [7:0] y, output logic [7:0] l); logic en; always_comb begin y = a ^ l; en = e & f; y = y + en; end always_latch if (en) l = d; endmodule
//@ lo_shared_block2 - clk=2
module lo_shared_block2(input clk, input e, f, input [7:0] a, d, output logic [7:0] y, output logic [7:0] l); logic en; always_comb begin en = e ^ f; y = a ^ l; if (en) y = y * 3; end always_latch if (en) l = d; endmodule
//@ lo_shared_star - clk=2
module lo_shared_star(input clk, input e, f, input [7:0] a, d, output logic [7:0] y, output logic [7:0] l); logic en; always @* begin en = e ^ f; y = l; if (a[0]) begin y = l + 1; en = e; end end always_latch if (en) l = d; endmodule
//@ lo_unpacked - clk=2
module lo_unpacked(input clk, input e, f, input [7:0] d, output logic [7:0] y); logic [7:0] m[2]; assign m[1] = {8{e & f}}; always_latch if (m[1][0]) m[0] = d; assign y = m[0]; endmodule
//@ lo_unpacked_chain - clk=2
module lo_unpacked_chain(input clk, input e, f, input [7:0] d, output logic [7:0] y); logic [7:0] m[4]; assign m[3] = {7'b0, e} + 1; assign m[2] = m[3] ^ {7'b0, f}; always_latch if (m[2][0]) m[0] = d; assign m[1] = m[0] + 1; assign y = m[1] ^ m[2]; endmodule
//@ lo_loop_block - clk=2
module lo_loop_block(input clk, input [79:0] x, input e, input [7:0] d, output logic [7:0] y, l); logic en; always_comb begin en = e; y = l; for (int i = 0; i < 80; i++) if (x[i]) begin y = y + i; en = ~en; end end always_latch if (en) l = d; endmodule
//@ lo_function - clk=2
module lo_function(input clk, input e, f, input [7:0] a, d, output logic [7:0] y, l); logic en; task automatic t(output logic en, output logic [7:0] y); en = e & f; y = l ^ a; if (en) y = y + 1; endtask always_comb t(en, y); always_latch if (en) l = d; endmodule
//@ lo_two_latches - clk=2
module lo_two_latches(input clk, input e, f, input [7:0] a, d, output logic [7:0] y, l, k); logic en, em; always_comb begin y = l ^ k; en = e & f; em = e ^ f; if (en) y = y + a; if (em) y = y * 5; end always_latch if (en) l = d; always_latch if (em) k = a; endmodule
//@ lo_two_latches_block - clk=2
module lo_two_latches_block(input clk, input e, f, input [7:0] a, d, output logic [7:0] l, k); always_latch begin if (e) l = d; if (f) k = l + a; end endmodule
//@ lo_chain_block - clk=2
module lo_chain_block(input clk, input e, f, input [7:0] a, d, output logic [7:0] l, k); logic g; always_latch if (g) l = d; always_latch begin if (f) k = l + a; end always_comb begin g = e; if (k[0]) g = 0; end endmodule
//@ lo_reg_enable - clk=2
module lo_reg_enable(input clk, input e, input [7:0] a, d, output logic [7:0] y, l); logic en, r; always_ff @(posedge clk) r <= e; always_comb begin y = l + a; en = r & ~a[0]; if (en) y = ~y; end always_latch if (en) l = d; endmodule
//@ lo_clock_gate - clk=2
module lo_clock_gate(input clk, input e, input [7:0] d, output logic [7:0] q); logic l; logic g; always_latch if (!clk) l = e; assign g = clk & l; always_ff @(posedge g) q <= q + d; endmodule
//@ lo_clock_gate_block - clk=2
module lo_clock_gate_block(input clk, input e, input [7:0] d, output logic [7:0] q, output logic o); logic l, g; always_latch if (!clk) l = e; always_comb begin g = clk & l; o = l ^ e; if (g) o = ~o; end always_ff @(posedge g) q <= q + d; endmodule
//@ lo_struct - clk=2
module lo_struct(input clk, input e, f, input [7:0] d, output logic [7:0] y); struct packed {logic en; logic [7:0] v;} s; assign s.en = e & f; always_latch if (s.en) s.v = d; assign y = s.v; endmodule
//@ lo_port_vector - clk=2
module lv(input en, input [7:0] d, output logic [7:0] q); always_latch if (en) q = d; endmodule
module lo_port_vector(input clk, input e, f, input [7:0] d, output [16:0] w); assign w[16] = e & f; lv u(w[16], d, w[7:0]); lv v(~w[16], w[7:0], w[15:8]); endmodule
//@ lo_unpacked_latch_array - clk=2
module lo_unpacked_latch_array(input clk, input [3:0] e, input [7:0] d, input [1:0] i, output logic [7:0] y); logic [7:0] m[4]; always_latch for (int k = 0; k < 4; k++) if (e[k]) m[k] = d + k; assign y = m[i]; endmodule
//@ lo_array_enable - clk=2
module lo_array_enable(input clk, input we, input [1:0] a, input [7:0] d, input [1:0] i, output logic [7:0] y); logic [7:0] m[4]; always_latch if (we) m[a] = d; assign y = m[i]; endmodule
//@ lo_array_enable_wire - clk=2
module lo_array_enable_wire(input clk, input w0, w1, input [1:0] a, input [7:0] d, input [1:0] i, output logic [7:0] y); logic [7:0] m[4]; logic we; always_comb begin y = m[i]; we = w0 & w1; if (we) y = y ^ 8'h80; end always_latch if (we) m[a] = d; endmodule
