module s1(input logic clk, input logic [7:0] d, output logic [7:0] q); struct {logic v; logic [7:0] d;} r; always_ff @(posedge clk) begin r.v <= 1; r.d <= d; end assign q = r.d; endmodule
module s2(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] p [0:3]; always_ff @(posedge clk) p <= '{d, p[0], p[1], p[2]}; assign q = p[3]; endmodule
module s3(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] p [0:3]; always_ff @(posedge clk) p[0:3] <= {d, p[0:2]}; assign q = p[3]; endmodule
module s4(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] p [4]; always_ff @(posedge clk) begin p[1:3] <= p[0:2]; p[0] <= d; end assign q = p[3]; endmodule
module s5(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] a [4], b [4]; always_comb begin b = a; b[1] = d; end always_ff @(posedge clk) a <= b; assign q = a[1]; endmodule
module s6(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [3:0][7:0] a; logic [7:0] b [4]; assign b = '{a[0],a[1],a[2],a[3]}; always_ff @(posedge clk) a <= {a[2:0], d}; assign q = b[3]; endmodule
module s7(input logic clk, input logic [3:0] d, output logic q); assign q = d inside {1,2,[4:6]}; endmodule
module s8(input logic clk, input logic [7:0] d, output logic [3:0] q); assign q = $countones(d) + $onehot(d) + $isunknown(d); endmodule
module s9(input logic clk, input logic [7:0] d [4], output logic [9:0] q); assign q = d.sum() with (10'(item)); endmodule
module s10(input logic clk, input logic [7:0] d [4], output logic [7:0] q); assign q = d.or(); endmodule
module s11(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] n; always_comb begin n = d; while (n > 10) n = n - 10; end assign q = n; endmodule
module s12(input logic clk, input logic [7:0] d, output logic [7:0] q); always_ff @(posedge clk) begin automatic int i = 0; do begin q[i] <= d[7-i]; i++; end while (i < 8); end endmodule
module s13(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] m [4]; always_comb foreach (m[i]) m[i] = d + i; function automatic logic [7:0] mx(input logic [7:0] v [4]); mx = 0; foreach (v[i]) if (v[i] > mx) mx = v[i]; endfunction assign q = mx(m); endmodule
module s14(input logic clk, input logic [7:0] d, output logic [7:0] q); typedef struct packed {logic [3:0] a, b;} t; function automatic t f(t x); x.a += 1; return x; endfunction assign q = f(t'(d)); endmodule
module s15(input logic clk, input logic [7:0] d, output logic [7:0] q); typedef struct packed {logic [3:0] a, b;} t; assign q = f(d).b; function automatic t f(t x); x.b += 1; return x; endfunction endmodule
module s16(input logic clk, input logic [7:0] d, output logic [7:0] q); enum logic [1:0] {A,B,C} s; always_ff @(posedge clk) s <= s.next(); assign q = s == s.last() ? d : s.num(); endmodule
module s17(input logic clk, input logic [7:0] d, output logic [7:0] q); task automatic t(input logic [7:0] a, output logic [7:0] b); b = a+1; endtask always_comb t(d, q); endmodule
module s18(input logic clk, input logic [7:0] d, output logic [7:0] q); task t(input logic [7:0] a); q <= a+1; endtask always_ff @(posedge clk) t(d); endmodule
module s19(input logic clk, input logic [7:0] d, output wire [7:0] q); assign q = d[0] ? d : 8'bz; assign q = d[0] ? 8'bz : ~d; endmodule
module s20(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] m [2][4]; always_ff @(posedge clk) begin m[0][0] <= d; for (int i=1;i<4;i++) m[0][i] <= m[0][i-1]; m[1] <= m[0]; end assign q = m[1][3]; endmodule
module s21(input logic clk, input logic rst, input logic [7:0] d, output logic [7:0] q); logic [7:0] m [4]; always_ff @(posedge clk) if (rst) m <= '{default:0}; else begin m[0] <= d; m[1:3] <= m[0:2]; end assign q = m[3]; endmodule
module s22(input logic clk, input logic [1:0] a, input logic [7:0] d, output logic [7:0] q); logic [7:0] m [4]; always_ff @(posedge clk) begin m[a] = d; q <= m[a^1]; end endmodule
module s23(input logic clk, input logic [7:0] d, output logic [7:0] q); assign q = d ** 2; endmodule
module s24(input logic clk, input logic [2:0] d, output logic [7:0] q); assign q = 2 ** d; endmodule
module s25(input logic clk, input logic [7:0] d, output logic [7:0] q); generate case (3) 1: assign q = d; 3: assign q = ~d; default: ; endcase endgenerate endmodule
module s26(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] a, b; always_ff @(posedge clk) {a, b} <= {b, d}; assign q = a; endmodule
module s27(input logic clk, input logic [7:0] d, output logic [7:0] q); buf (q[0], d[0]); not n[2:0] (q[3:1], d[3:1]); and #1 (q[4], d[4], d[5]); xor (q[5], d[5], d[6], d[7]); bufif1 (q[6], d[6], d[0]); pullup(q[7]); endmodule
module s28(input logic clk, input logic [7:0] d, output logic [7:0] q); always_ff @(posedge clk) begin q <= d; $display("x %d", d); if (d > 250) $warning("big"); end initial $dumpfile("x"); endmodule
module s29(input logic clk, input logic [7:0] d, output logic [7:0] q); localparam string S = "abc"; localparam logic [23:0] V = "abc"; assign q = d + V[7:0] + S.len(); endmodule
module s30(input logic clk, input logic [7:0] d, output logic [7:0] q); alias_ u(.*); endmodule
module alias_(input logic clk, input logic [7:0] d, output logic [7:0] q); assign q = d; endmodule
module s31(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] m [4] = '{1,2,3,4}; always_ff @(posedge clk) m[d[1:0]] <= d; assign q = m[d[3:2]]; endmodule
module s32(input logic clk, input logic [15:0] a, input logic we, input logic [7:0] d, output logic [7:0] q); logic [7:0] m [65536]; initial for (int i=0;i<65536;i++) m[i] = 0; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end endmodule
module s33(input logic clk, rst_n, input logic [15:0] a, input logic we, input logic [7:0] d, output logic [7:0] q); logic [7:0] m [1024]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<1024;i++) m[i] <= 0; else if (we) m[a[9:0]] <= d; always_ff @(posedge clk) q <= m[a[9:0]]; endmodule
module s34(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] s [$]; always_ff @(posedge clk) begin s.push_back(d); if (s.size() > 3) q <= s.pop_front(); end endmodule
module s35(input logic clk, input logic [7:0] d, output logic [7:0] q); u_if i(); assign i.a = d; assign q = i.f(3); endmodule
interface u_if; logic [7:0] a; function automatic logic [7:0] f(int k); return a + k; endfunction endinterface
module s36(input logic clk, input logic [7:0] d, output logic [7:0] q); always_ff @(posedge clk) priority casez (d) 8'b1???????: q <= 1; 8'b01??????: q <= 2; default: q <= 3; endcase endmodule
module s37(input logic clk, input logic [7:0] d, output logic [7:0] q); sub37 #(.T(logic signed [3:0])) u(clk, d[3:0], q); endmodule
module sub37 #(parameter type T=int, localparam int W=$bits(T)) (input logic clk, input T d, output logic [7:0] q); always_ff @(posedge clk) q <= 8'(d) + W; endmodule
module s38(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] x; always_ff @(posedge clk) x <= d; assign #2 q = x; endmodule
module s39(input logic clk, input logic [7:0] d, output logic [7:0] q); wire [7:0] #1 w = d; assign q = w; specify (d => q) = 2; endspecify endmodule
