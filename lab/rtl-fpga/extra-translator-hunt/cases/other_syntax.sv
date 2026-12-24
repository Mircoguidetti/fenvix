//@ os_dly_nb - clk=2
module os_dly_nb(input clk, input [7:0] a, output logic [7:0] q, r); always @(posedge clk) begin q <= #1 a; r <= #1 q + 1; end endmodule
//@ os_dly_macro - clk=2
`define TP #1
module os_dly_macro(input clk, input [7:0] a, output logic [7:0] q, r); always @(posedge clk) begin q <= `TP a; r <= q; end endmodule
//@ os_dly_assign - clk=2
module os_dly_assign(input clk, input [7:0] a, output [7:0] q); assign #2 q = a ^ 8'h55; endmodule
//@ os_dly_block - clk=2
module os_dly_block(input clk, input [7:0] a, output logic [7:0] q, r); always @(posedge clk) begin #1 q = a; r = q; end endmodule
//@ os_dly_zero - clk=2
module os_dly_zero(input clk, input [7:0] a, output logic [7:0] q, r); always @(posedge clk) begin q = a; r <= #0 q; end endmodule
//@ os_dly_wire - clk=2
module os_dly_wire(input clk, input [7:0] a, output logic [7:0] q); wire #1 ck = clk; always @(posedge ck) q <= a; endmodule
//@ os_dly_gate - clk=2
module os_dly_gate(input clk, input a, b, output q); and #(1, 2) g(q, a, b); endmodule
//@ os_dly_mixed - clk=2
module os_dly_mixed(input clk, input [7:0] a, output logic [7:0] q, r); always @(posedge clk) q <= #1 a; always @(posedge clk) r <= q; endmodule
//@ os_specify - clk=2
module os_specify(input clk, input a, output q); specify (a => q) = 1; endspecify assign q = ~a; endmodule
//@ os_assert_immediate - clk=2
module os_assert_immediate(input clk, input [7:0] a, output logic [7:0] q, n); initial n = 0; always @(posedge clk) begin assert (a != 3) else n <= n + 1; q <= a; end endmodule
//@ os_assert_pass - clk=2
module os_assert_pass(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; always @(posedge clk) assert (a[0]) n <= n + 1; else n <= n - 1; endmodule
//@ os_assert_comb - clk=2
module os_assert_comb(input clk, input [7:0] a, output logic [7:0] y); always_comb begin y = a; assert (a[1]) else y = ~a; end endmodule
//@ os_assert_property - clk=2
module os_assert_property(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; assert property (@(posedge clk) a[0]) n <= n + 1; else n <= n + 3; endmodule
//@ os_cover - clk=2
module os_cover(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; cover property (@(posedge clk) a[0]) n <= n + 1; endmodule
//@ os_assume - clk=2
module os_assume(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; always @(posedge clk) assume (a[2]) else n <= n + 1; endmodule
//@ os_unique_if - clk=2
module os_unique_if(input clk, input [7:0] a, output logic [7:0] y); always_comb begin y = 0; unique if (a[0]) y = 1; else if (a[1]) y = 2; else if (a[2]) y = 3; end endmodule
//@ os_unique_case_overlap - clk=2
module os_unique_case_overlap(input clk, input [7:0] a, output logic [7:0] y); always_comb begin y = 0; unique casez (a[3:0]) 4'b???1: y = 1; 4'b??1?: y = 2; 4'b?1??: y = 3; endcase end endmodule
//@ os_unique_case_miss - clk=2
module os_unique_case_miss(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) unique case (a[1:0]) 0: y <= 1; 1: y <= 2; endcase endmodule
//@ os_priority_case - clk=2
module os_priority_case(input clk, input [7:0] a, output logic [7:0] y); always_comb begin y = 9; priority case (1'b1) a[0]: y = 1; a[1]: y = 2; endcase end endmodule
//@ os_parallel_case - clk=2
module os_parallel_case(input clk, input [7:0] a, output reg [7:0] y); always @* case (1'b1) // synopsys parallel_case full_case
 a[0]: y = 1; a[1]: y = 2; a[2]: y = 4; endcase endmodule
//@ os_reduce_with - clk=2
module os_reduce_with(input clk, input [7:0] a, output logic [31:0] s); logic [7:0] m[4]; always_comb begin foreach (m[i]) m[i] = a >> i; s = m.sum with (32'(item) * 2); end endmodule
//@ os_reduce_sum - clk=2
module os_reduce_sum(input clk, input [7:0] a, output logic [31:0] s, output logic [7:0] p, x); logic [7:0] m[4]; always_comb begin foreach (m[i]) m[i] = a + 8'(i * 77); s = m.sum(); p = m.product(); x = m.xor(); end endmodule
//@ os_reduce_count - clk=2
module os_reduce_count(input clk, input [7:0] a, output logic [31:0] s); logic m[8]; always_comb begin foreach (m[i]) m[i] = a[i]; s = m.sum with (int'(item)); end endmodule
//@ os_pattern_default - clk=2
module os_pattern_default(input clk, input [7:0] a, output logic [31:0] y); typedef struct packed { logic [3:0] k; logic [7:0] d; logic v; } t; t s; always_comb begin s = '{v: a[0], default: a[4:1]}; y = 32'(s); end endmodule
//@ os_pattern_type - clk=2
module os_pattern_type(input clk, input [7:0] a, output logic [31:0] y); typedef struct packed { logic [3:0] k; logic [7:0] d; logic v; } t; t s; always_comb begin s = '{logic: 1'b1, default: a}; y = 32'(s); end endmodule
//@ os_pattern_index - clk=2
module os_pattern_index(input clk, input [7:0] a, output logic [31:0] y); logic [7:0] m[4]; always_comb begin m = '{2: a, default: ~a}; y = {m[3], m[2], m[1], m[0]}; end endmodule
//@ os_pattern_repeat - clk=2
module os_pattern_repeat(input clk, input [7:0] a, output logic [31:0] y); logic [7:0] m[4]; always_comb begin m = '{2{a, 8'(a + 1)}}; y = {m[3], m[2], m[1], m[0]}; end endmodule
//@ os_pattern_packed - clk=2
module os_pattern_packed(input clk, input [7:0] a, output logic [31:0] y); logic [3:0][7:0] m; always_comb begin m = '{0: a, 3: a + 1, default: 8'h5a}; y = m; end endmodule
//@ os_bind - clk=2
module os_bound(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; always @(posedge clk) n <= n + a; endmodule
module os_leaf(input clk, input [7:0] a, output [7:0] q); wire [7:0] n; assign q = n ^ a; endmodule
bind os_leaf os_bound b(.*);
module os_bind(input clk, input [7:0] a, output [7:0] q); os_leaf u(.*); endmodule
//@ os_alias - clk=2
module os_alias(input clk, input [7:0] a, output [7:0] q); wire [7:0] w; wire [3:0] h; alias w[7:4] = h; assign w = a; assign q = {4'd0, h}; endmodule
//@ os_clocking - clk=2
module os_clocking(input clk, input [7:0] a, output logic [7:0] q); clocking cb @(posedge clk); input a; endclocking always @(posedge clk) q <= cb.a; endmodule
//@ os_time - clk=2
module os_time(input clk, output logic [63:0] q); always @(posedge clk) q <= $time; endmodule
//@ os_random - clk=2
module os_random(input clk, output logic [31:0] q); always @(posedge clk) q <= $random; endmodule
//@ os_plusargs - clk=2
module os_plusargs(input clk, output logic q); initial q = 1'($test$plusargs("none")); endmodule
//@ os_display_effect - clk=2
module os_display_effect(input clk, input [7:0] a, output logic [7:0] n); function automatic [7:0] f(input [7:0] k); f = k + 1; endfunction initial n = 0; always @(posedge clk) begin if (a == 8'hff) $display("%d", f(a)); n <= f(n); end endmodule
//@ os_finish - clk=2
module os_finish(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; always @(posedge clk) begin n <= n + 1; if (n == 20) $finish; end endmodule
//@ os_initial_forever - clk=2
module os_initial_forever(input clk, input [7:0] a, output logic [7:0] n); initial begin n = 0; forever @(posedge clk) n = n + a; end endmodule
//@ os_initial_wait_edges - clk=2
module os_initial_wait_edges(input clk, input [7:0] a, output logic [7:0] n); initial begin n = 0; repeat (3) @(posedge clk); n = a; end endmodule
//@ os_always_no_list - clk=2
module os_always_no_list(input clk, input [7:0] a, output logic [7:0] n); always begin @(posedge clk); n = a; @(posedge clk); n = ~a; end endmodule
//@ os_event - clk=2
module os_event(input clk, input [7:0] a, output logic [7:0] n); event e; initial n = 0; always @(posedge clk) if (a[0]) -> e; always @(e) n <= n + 1; endmodule
//@ os_event_nb - clk=2
module os_event_nb(input clk, input [7:0] a, output logic [7:0] n); event e; initial n = 0; always @(posedge clk) if (a[0]) ->> e; always @(e) n <= n + 1; endmodule
//@ os_edge_word - clk=2
module os_edge_word(input clk, input [7:0] a, output logic [7:0] n); initial n = 0; always @(edge clk) n <= n + a; endmodule
//@ os_vector_edge - clk=2
module os_vector_edge(input clk, input [7:0] a, output logic [7:0] n); logic [3:0] c = 0; initial n = 0; always @(posedge clk) c <= c + 1; always @(posedge c) n <= n + a; endmodule
//@ os_expression_edge - clk=2
module os_expression_edge(input clk, input [7:0] a, output logic [7:0] n); logic [3:0] c = 0; initial n = 0; always @(posedge clk) c <= c + 1; always @(posedge (c[1] & c[0])) n <= n + a; endmodule
//@ os_string_case - clk=2
module os_string_case #(parameter string S = "ab")(input clk, input [7:0] a, output logic [7:0] y); generate if (S == "ab") assign y = a; else assign y = ~a; endgenerate endmodule
//@ os_string_bits - clk=2
module os_string_bits(input clk, input [7:0] a, output logic [23:0] y); localparam [23:0] K = "xy"; assign y = K ^ a; endmodule
//@ os_localparam_function - clk=2
module os_localparam_function(input clk, input [7:0] a, output logic [31:0] y); function automatic int f(int n); int s = 0; for (int i = 0; i < n; i++) s = s * 3 + i; return s; endfunction localparam int K = f(25); assign y = K + a; endmodule
//@ os_array_param - clk=2
module os_array_param(input clk, input [7:0] a, output logic [31:0] y); localparam int K [4] = '{1, -2, 3, -4}; assign y = K[a[1:0]] >>> 1; endmodule
//@ os_array_param_2d - clk=2
module os_array_param_2d(input clk, input [7:0] a, output logic signed [31:0] y); localparam logic signed [7:0] K [2][3] = '{'{1, -2, 3}, '{-4, 5, -6}}; assign y = K[a[0]][a[2:1] % 3]; endmodule
//@ os_const_array_out - clk=2
module os_const_array_out(input clk, input [7:0] a, output logic [7:0] y); localparam logic [7:0] K [0:4] = '{1, 2, 3, 4, 5}; assign y = K[a[2:0]]; endmodule
//@ os_queue - clk=2
module os_queue(input clk, input [7:0] a, output logic [31:0] y); int k[$]; always @(posedge clk) begin k.push_back(a); if (k.size() > 3) void'(k.pop_front()); y <= k[0]; end endmodule
//@ os_config_time - clk=2
`timescale 1ns/1ps
module os_config_time(input clk, input [7:0] a, output logic [7:0] q); timeunit 1ns; always @(posedge clk) q <= #0.5 a; endmodule
