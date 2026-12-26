// side effects and statics, sequential
module s1(input clk, input ck, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
function [7:0] keep(input [7:0] x, input e); reg [7:0] t; begin if (e) t = x; keep = t; end endfunction
always_ff @(posedge clk) o <= keep(a, b[0]); always_ff @(posedge ck) q <= keep(b, a[0]);
endmodule
module s2(input clk, input ck, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
task st(input [7:0] x); reg [7:0] c; begin c = c + x; o <= c; end endtask
always @(posedge clk) begin if (a[0]) st(a); st(b); end assign q = st.c;
endmodule
module s3(input clk, input ck, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
logic [7:0] n; function automatic logic [7:0] pop(); pop = n; n = n - 1; endfunction
always_ff @(posedge clk or negedge rst_n) if (!rst_n) n = 9; else begin o <= pop(); q <= pop() + pop(); if (n < 3) n = a; end
endmodule
module s4(input clk, input ck, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
int cnt [2]; function automatic int inc(int i); cnt[i] = cnt[i] + 1; return cnt[i]; endfunction
always_ff @(posedge clk) begin int t; t = inc(a[0]); if (b[0]) t += inc(b[1]); o <= t; end always_ff @(negedge clk) q <= cnt[0] ^ cnt[1];
endmodule
module s5(input clk, input ck, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
logic [7:0] m [4]; task automatic swap(input int i, j); logic [7:0] t; t = m[i]; m[i] = m[j]; m[j] = t; endtask
always_ff @(posedge clk or negedge rst_n) if (!rst_n) foreach (m[i]) m[i] = i * 17; else begin swap(a[1:0], b[1:0]); if (a[7]) swap(0, a[3:2]); m[b[3:2]] += a; o <= m[0]; q <= m[a[5:4]]; end
endmodule
module s6(input clk, input ck, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
event e; logic [7:0] x; always @(posedge clk) begin x = a; -> e; end always @(e) o = x + 1; assign q = o;
endmodule
module s7(input clk, input ck, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
logic [7:0] acc; always_ff @(posedge clk) begin : p for (int i = 0; i < 8; i++) begin : l if (a[i]) begin acc[i] <= b[i]; disable p; end end acc <= acc + 1; end assign o = acc; always_latch if (ck) q = acc;
endmodule
module s8(input clk, input ck, input rst_n, input [7:0] a, b, output logic [7:0] o, q);
logic [7:0] x, y; assign y = x + 1; always @(posedge clk) begin x = a; if (y[0]) x = b; o <= y; q <= x; end
endmodule
