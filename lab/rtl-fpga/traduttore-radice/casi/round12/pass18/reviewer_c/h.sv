//--- lz1
module t(input clk, input [7:0] a, output logic [15:0] o); always_comb begin automatic logic [15:0] d = 0; o = 16'd1000 / d + 16'd3; end endmodule
//--- lz2
module t(input clk, input [7:0] a, output logic [15:0] o, output logic [15:0] p); logic [15:0] d, n; always_ff @(posedge clk) begin d = 0; n = 1000; o <= n / d + 16'd3 + a; p <= n % d + 3; end endmodule
//--- lz3
module t(input clk, input [7:0] a, output logic [15:0] o); always_ff @(posedge clk) begin for (int i = 0; i < 3; i++) o[i*5 +: 5] <= 5'(20 / i + 3); end endmodule
//--- lz4
module t(input clk, input [7:0] a, output logic [15:0] o); function automatic [15:0] q(input [15:0] n, d); return n / d + 3; endfunction assign o = q(1000, 0) + a; endmodule
//--- lz5
module t(input clk, input [7:0] a, output logic [31:0] o); always_comb begin o = 0; for (int i = 0; i < 4; i++) o += 100 / i + a; end endmodule
//--- lz6
module t(input clk, input [7:0] a, output logic [31:0] o, p); logic signed [31:0] z; always_comb begin z = 0; o = z ** -1 + 5; p = 7 % z + 5; end endmodule
//--- lz7
module t(input clk, input [7:0] a, output logic [7:0] o, p); logic [95:0] m; logic [6:0] n; always_ff @(posedge clk) begin m = '1; n = 90; o <= m[n +: 8] + 1; p <= m[n +: 8]; end endmodule
//--- lz8
module t(input clk, input [7:0] a, output logic [7:0] o, p); logic [15:0] m; logic [4:0] n; always_ff @(posedge clk) begin m = '1; n = 12; o <= m[n +: 8] + 1; p <= m[n +: 8]; end endmodule
//--- lz9
module t(input clk, input [7:0] a, output logic [7:0] o, p); logic [15:0] m; always_comb m = {8'hff, a}; wire [4:0] n = 12; assign o = m[n +: 8] + 1; assign p = m[n +: 8] ^ a; endmodule
//--- lza
module t(input clk, input [7:0] a, output logic [31:0] o, p); logic [31:0] x[4]; always_comb begin for (int i=0;i<4;i++) x[i] = 60 / i; o = x[0] + 3; p = x[1] + a; end endmodule
