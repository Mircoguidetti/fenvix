module sub(input [7:0] d, output [7:0] q); assign q = d + 1; endmodule
module t_q1(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; always_ff @(posedge clk) if (a[0]) o <= a; else o <= k[12 +: 8]; endmodule
module t_q2(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0; always_ff @(posedge clk) if (a[0]) o <= a; else o <= n / n; endmodule
module t_q3(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] n = 0; always_comb if (n / n == 1) o = a; else o = 0; endmodule
module t_q4(input clk, input [7:0] a, output logic [7:0] o); localparam [15:0] K = 16'hf731; always_comb if (K[12 +: 8] == 8'h0f) o = a; else o = ~a; endmodule
module t_q5(input clk, input [7:0] a, output logic [7:0] o); parameter [31:0] CFG = 32'hf7315a5a; for (genvar i = 0; i < 8; i++) always_comb o[i] = a[i] ^ (CFG[i*4 +: 8] == 8'h0f); endmodule
module t_q6(input clk, input [7:0] a, output [31:0] o); wire [31:0] cfg = 32'hf7315a5a; for (genvar i = 0; i < 4; i++) begin : g sub s(cfg[i*8+4 +: 8], o[i*8 +: 8]); end endmodule
module t_q7(input clk, input [7:0] a, output logic [31:0] o); wire [31:0] cfg = 32'hf7315a5a; for (genvar i = 0; i < 4; i++) begin : g always_ff @(posedge clk) if (cfg[i*8+4 +: 8] == 8'h0f) o[i*8 +: 8] <= a; else o[i*8 +: 8] <= a + 1; end endmodule
module t_q8(input clk, input [7:0] a, output logic [7:0] o); wire [15:0] k = 16'hf731; always_ff @(posedge clk) if (a[0]) o <= k[12 +: 8]; else if (a[1]) o <= a; endmodule
