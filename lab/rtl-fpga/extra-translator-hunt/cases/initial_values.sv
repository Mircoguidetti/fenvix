//@ i_decl - clk=2
module i_decl(input clk, input [7:0] d, output logic [7:0] q = 8'h5a, output logic [7:0] r); logic [7:0] a = 8'd3, b = a + 8'd4; always_ff @(posedge clk) begin q <= q + d; b <= b ^ a; end assign r = b; endmodule
//@ i_order - clk=2
module i_order(input clk, input d, output logic [7:0] q); logic [7:0] a = 1; initial a = a + 5; initial a = a * 2; initial q = a; always_ff @(posedge clk) q <= q + d; endmodule
//@ i_comb_from_init - clk=2
module i_comb_from_init(input clk, input [3:0] d, output [3:0] y); logic [3:0] k; initial k = 4'd9; assign y = d ^ k; endmodule
//@ i_neg_first - clk=2
module i_neg_first(input clk, input [3:0] d, output logic [3:0] q, r); initial q = 4'd3; always_ff @(negedge clk) q <= q + d; always_ff @(posedge clk) r <= q; endmodule
//@ i_clk_like_reg - clk=2
module i_clk_like_reg(input clk, output logic t, output logic [3:0] n); initial t = 1'b1; always_ff @(posedge clk) t <= ~t; initial n = 7; always_ff @(posedge t) n <= n + 1; endmodule
//@ i_function - clk=2
module i_function(input clk, input [2:0] a, output [7:0] q); logic [7:0] m [0:7]; function automatic [7:0] crc(input [7:0] x); crc = x; for (int i = 0; i < 8; i++) crc = crc[7] ? (crc << 1) ^ 8'h07 : crc << 1; endfunction initial for (int i = 0; i < 8; i++) m[i] = crc(8'(i)); assign q = m[a]; endmodule
//@ i_function_state - clk=2
module i_function_state(input clk, input d, output logic [7:0] s, output logic [7:0] u); function [7:0] nxt(input dummy); reg [7:0] l; begin l = l * 5 + 3; nxt = l; end endfunction initial begin s = nxt(0); s = s ^ nxt(0); u = nxt(1); end always_ff @(posedge clk) begin s <= nxt(d); u <= u + d; end endmodule
//@ i_real - clk=2
module i_real(input clk, input d, output logic [7:0] s); real r; initial begin r = 1.5; s = 8'(int'(r * 4.0)); end always_ff @(posedge clk) s <= s + d; endmodule
//@ i_int_unset - clk=2
module i_int_unset(input clk, input d, output int q, output logic [3:0] z); int c; always_ff @(posedge clk) begin c <= c + int'(d); z <= {z[2:0], ~^z}; end assign q = c; endmodule
//@ i_nba_in_init - clk=2
module i_nba_in_init(input clk, input d, output logic [3:0] a, b); initial begin a <= 4'd5; b = 4'd2; end always_ff @(posedge clk) begin a <= a + d; b <= a; end endmodule
//@ i_struct - clk=2
module i_struct(input clk, input d, output logic [11:0] o); typedef struct packed { logic [3:0] a; logic [7:0] b; } t; t s = '{a: 4'hc, b: 8'h21}; always_ff @(posedge clk) begin s.a <= s.a + d; s.b <= {s.b[6:0], s.b[7]}; end assign o = s; endmodule
//@ i_array_nested - clk=2
module i_array_nested(input clk, input [1:0] a, input b, input w, output [3:0] o); logic [3:0] m [0:2][0:1] = '{'{1, 2}, '{3, 4}, '{5, 6}}; always_ff @(posedge clk) if (w) m[a][b] <= m[a][b] + 7; assign o = m[a][b]; endmodule
//@ i_final_and_static - clk=2
module i_final_and_static(input clk, input d, output logic [7:0] q); always_ff @(posedge clk) begin static logic [7:0] n = 8'd100; n = n + d; q <= n; end final $display("%d", q); endmodule
//@ i_always_static_auto - clk=2
module i_always_static_auto(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) begin automatic logic [7:0] n = d; for (int i = 0; i < 3; i++) begin automatic logic [7:0] k = n >> i; n = n + k; end q <= n; end endmodule
//@ i_wide - clk=2
module i_wide(input clk, input d, output logic [129:0] q = {2'b10, 128'hdeadbeef_01234567_89abcdef_00000001}); always_ff @(posedge clk) q <= {q[128:0], q[129] ^ d}; endmodule
//@ i_const_reg - clk=2
module i_const_reg(input clk, input [3:0] d, output [3:0] o, output [3:0] p); reg [3:0] c = 4'd6; reg [3:0] e; assign o = d + c; assign p = d + e; endmodule
//@ i_xinit - clk=2
module i_xinit(input clk, input d, output logic [3:0] q, output logic [3:0] w); initial q = 4'bx1x0; initial w = 'x; always_ff @(posedge clk) begin q <= q + d; w <= w + q; end endmodule
//@ i_event_at_zero rst_n clk=2
module i_event_at_zero(input clk, rst_n, input [3:0] d, output logic [3:0] q); wire r = ~rst_n; always_ff @(posedge clk or posedge r) if (r) q <= 4'd9; else q <= q + d; endmodule
