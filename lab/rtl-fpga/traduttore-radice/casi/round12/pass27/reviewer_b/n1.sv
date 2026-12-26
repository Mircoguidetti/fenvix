// functions/tasks with side effects in odd places
module n1(input clk, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
logic [7:0] n; 
task automatic bump(input logic [7:0] x, output logic [7:0] y); fork begin n = n + x; end join y = n; endtask
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin n = 0; o <= 0; end else begin logic [7:0] t; bump(a, t); o <= t; if (b[0]) bump(b, t); q <= t; end
endmodule
module n2(input clk, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
logic [7:0] st; 
always_ff @(posedge clk) begin int k; k = 0; while (k < 8 && !a[k[2:0]]) k++; o <= 8'(k); st[a[2:0]++ & 3'd7] <= b[0]; q <= st; end
endmodule
module n3(input clk, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
logic [2:0] p; logic [7:0] m [0:7];
always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= 0; else begin m[p] <= a; p <= p + 1; if (b[0]) begin m[p + 3'd1] <= b; p <= p + 2; end end
assign o = m[p - 3'd1], q = m[b[2:0]];
endmodule
module n4(input clk, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
function automatic logic [7:0] rev(input logic [7:0] x); for (int i = 0; i < 8; i++) rev[7-i] = x[i]; endfunction
function automatic int first(input logic [7:0] x); foreach (x[i]) if (x[i]) return i; return -1; endfunction
always_ff @(posedge clk) begin o <= rev(a) + 8'(first(b)); q <= 8'(first(rev(a) & b)) ; end
endmodule
module n5(input clk, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
typedef struct packed { logic [3:0] x; union packed { logic [3:0] u; struct packed { logic [1:0] h, l; } s; } y; } t_t;
t_t r [0:1]; t_t w;
always_comb begin w = r[a[0]]; w.y.s.h ^= b[1:0]; {w.x, w.y.s.l} += 6'd5; end
always_ff @(posedge clk) begin r[b[7]] <= w; r[~b[7]].y.u <= a[3:0]; end
assign o = r[0], q = r[1];
endmodule
module n6(input clk, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
logic [7:0] sh [3:0];
always_ff @(posedge clk) begin sh <= {sh[2:0], a}; if (b[0]) sh[0] <= b; end
assign o = sh[3]; always_ff @(posedge clk) q <= sh[b[1:0]];
endmodule
module n7(input clk, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
logic c; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {c, o} <= 0; else {c, o} <= c ? {1'b0, a} + b : {o[0], a ^ b};
always_ff @(posedge clk, negedge rst_n) if (~rst_n) q <= '1; else priority case (1'b1) a[0]: q <= b; a[1]: q <= q + 1; default: q <= {q[6:0], c}; endcase
endmodule
module n8(input clk, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
logic [7:0] x, y; always @(posedge clk) begin x = a; y <= x; x = x + b; o <= x; end
always @(negedge clk) q = x ^ y;
endmodule
module n9(input clk, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
logic [7:0] mem [0:15]; logic [3:0] ad; integer i;
initial for (i = 0; i < 16; i = i + 1) mem[i] = i * i;
always @(posedge clk) begin if (b[7]) mem[a[3:0]] <= b; ad <= a[7:4]; end
assign o = mem[ad]; always @(posedge clk) begin q <= mem[a[3:0]]; if (b[7] & b[6]) for (i = 0; i < 4; i = i + 1) mem[{a[7:6], i[1:0]}][i] <= 1; end
endmodule
