module t20(input clk, a, output logic [7:0] q); logic [7:0] m [2]; always @(posedge clk) m[a] <= m[~a] + 1; always @(m[0] or m[1]) q = 8'd7; endmodule
module t21(input clk, a, output logic [7:0] q); logic [7:0] m [2]; always @(posedge clk) m[a] <= m[~a] + 1; always @(m[0] or m[1] or a) q = m[a]; endmodule
module t22(input clk, a, output logic [7:0] q, r); logic s, t; always @(posedge clk) begin s <= a; t <= s; end wire z = 0; always @(s or t or posedge z) q = 8'd7; always @(s or t) r = 8'd3; endmodule
module t23(input clk, a, rst, output logic [7:0] q); logic s; wire z = 0; always @(posedge clk or posedge rst) if (rst) s <= 0; else s <= a; always @(s or posedge z) q = s ? 5 : 6; endmodule
module sub24(input clk, rst, input [7:0] d, output logic [7:0] q); logic [7:0] r; always @(posedge clk) r <= d; always @(r or posedge rst) if (rst) q = 0; else q = r + 1; endmodule
module t24(input clk, input [7:0] d, output [7:0] q); sub24 u(.clk, .rst(1'b0), .d, .q); endmodule
module sub25(input clk, rst, input [7:0] d, output logic [7:0] q); logic [7:0] r; always @(posedge clk) r <= d; always @(r or posedge rst) if (rst) q = 0; else q = r + 1; endmodule
module t25(input clk, input [7:0] d, output [7:0] q, p); sub25 u(.clk, .rst(1'b0), .d, .q); sub25 v(.clk, .rst(1'b1), .d, .q(p)); endmodule
module t26(input clk, a, output logic [7:0] q); logic s; initial s = 1; wire z = 0; always @(posedge clk) s <= a; always @(s or posedge z) q = s ? 5 : 6; endmodule
module t27(input clk, a, en, output logic [7:0] q); logic s; wire z = 0; always_latch if (en) s = a; always @(s or posedge z) q = s ? 5 : 6; endmodule
