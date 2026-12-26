module sub(input [7:0] d, output [7:0] q); assign q = d + 1; endmodule
module t_r1(input clk, input [7:0] a, output [7:0] o); wire [15:0] k = 16'hf731; wire [3:0] n = 12; sub s(k[n +: 8], o); endmodule
module t_r2(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; wire [3:0] n = 12; always_comb if (k[n +: 8] == 8'h0f) o = a; else o = ~a; endmodule
module t_r3(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731;  wire [3:0] n = 12; always_comb case (k[n +: 8]) 8'h0f: o = a; 0: o = 5; default: o = ~a; endcase endmodule
module t_r4(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; wire [3:0] n = 14; always_ff @(posedge clk iff k[n +: 4] == 3) o <= a; endmodule
module t_r5(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; wire [3:0] n = 12; always_ff @(posedge clk) if (a[0]) o <= a; else o <= k[n +: 8]; endmodule
module t_r6(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0, m = 0; always_ff @(posedge clk) if (n / m == 1) o <= a; else o <= ~a; endmodule
module t_r7(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0, m = 0; sub s(n / m, o); endmodule
module t_r8(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0, m = 0; always_ff @(posedge clk) if (a[0]) o <= a; else o <= n / m; endmodule
module t_r9(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0, m = 0; always_ff @(posedge clk) if (a[0]) o <= a; else o <= (n % m) + 3; endmodule
module t_ra(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0; always_ff @(posedge clk) if (a[0]) o <= a; else o <= (a / n) + 3; endmodule
module t_rb(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0; always_comb if (a / n == 0) o = 3; else o = a / n + 3; endmodule
module t_rc(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0; always_comb if (a / n + 1 == 1) o = 3; else o = 4; endmodule
module t_rd(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0; sub s(a / n + 8'd3, o); endmodule
module t_re(input clk, input [7:0] a, output logic [7:0] o); localparam N = 0; always_comb if (a / N + 1 == 1) o = 3; else o = 4; endmodule
module t_rf(input clk, input [7:0] a, output logic [7:0] o); localparam N = 0; assign o = a / N + 1; endmodule
module t_rg(input clk, input [7:0] a, output logic [7:0] o); localparam N = 0; sub s(8'(a % N + 1), o); endmodule
module t_rh(input clk, input [7:0] a, output logic [7:0] o); wire [79:0] k = '1; wire [6:0] n = 76; always_ff @(posedge clk) if (a[0]) o <= a; else o <= k[n +: 8]; endmodule
module t_ri(input clk, input [7:0] a, output logic [7:0] o); wire [79:0] k = '1; always_comb if (k[76 +: 8] == 15) o = a; else o = k[79:73] + k[81:78]; endmodule
module t_rj(input clk, input [7:0] a, output logic [7:0] o); logic [15:0] k; always_ff @(posedge clk) k <= {a, a}; always_comb if (k[12 +: 8] == 15) o = a; else o = k[17:14]; endmodule
module t_rk(input clk, input [7:0] a, output logic [7:0] o); logic [15:0] k; always_ff @(posedge clk) k <= {a, a}; sub s(k[12 +: 8], o); endmodule
