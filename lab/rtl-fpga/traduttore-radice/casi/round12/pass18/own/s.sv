module s1(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output [7:0] o); logic [7:0] m [16]; assign o = m[b[3:0]]; always_ff @(posedge clk) m[$signed(a[3:0])] <= b; endmodule
module s2(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output [7:0] o); logic [7:0] m [16]; assign o = m[b[3:0]]; always_ff @(posedge clk) m[c >>> 1] <= b; endmodule
module s3(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output [7:0] o); logic [7:0] m [16]; assign o = m[b[3:0]]; always_ff @(posedge clk) m[-c] <= b; endmodule
module s4(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output [7:0] o); logic [7:0] m [16]; assign o = m[b[3:0]]; always_ff @(posedge clk) m[c + 4'sd1] <= b; endmodule
module s5(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output logic [15:0] o); always_ff @(posedge clk) o[$signed(a[5:2])] <= b[0]; endmodule
module s6(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output logic [15:0] o); always_ff @(posedge clk) o[a[0] ? c : 4'sd2] <= b[0]; endmodule
module s7(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output logic [15:0] o); always_ff @(posedge clk) o[4'(c)] <= b[0]; endmodule
module s8(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output logic [15:0] o); always_ff @(posedge clk) o[signed'({a[0], 3'd1})] <= b[0]; endmodule
module s9(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output logic [15:0] o); always_ff @(posedge clk) o[$unsigned(c)] <= b[0]; endmodule
module s10(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output [7:0] o); typedef struct packed {logic signed [3:0] i; logic [3:0] j;} p_t; p_t p; assign p = a; logic [7:0] m [16]; assign o = m[b[3:0]]; always_ff @(posedge clk) m[p.i] <= b; endmodule
module s11(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output [7:0] o); logic signed [3:0] t [2]; assign t[0] = c; assign t[1] = b[3:0]; logic [7:0] m [16]; assign o = m[b[3:0]]; always_ff @(posedge clk) m[t[a[0]]] <= b; endmodule
module s12(input clk, input [7:0] a, input signed [3:0] c, input [7:0] b, output [7:0] o); function signed [3:0] f(input [3:0] x); f = x + 1; endfunction logic [7:0] m [16]; assign o = m[b[3:0]]; always_ff @(posedge clk) m[f(a[3:0])] <= b; endmodule
