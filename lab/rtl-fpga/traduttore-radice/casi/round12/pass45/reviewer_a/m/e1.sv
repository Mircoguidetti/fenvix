module s1(input a, input z, input [7:0] d, output logic [7:0] q); always @(a or posedge z) q = d; endmodule
module t01(input clk, a, input [7:0] d, output [7:0] q, r); s1 u(.a, .z(), .d, .q(q)); s1 v(.a, .z(1'b1), .d(8'd3), .q(r)); endmodule
module t02(input clk, a, input [7:0] d, output logic [7:0] q); parameter Z = 0; wire z = Z; always @(a or negedge z) q = 8'd9; endmodule
module t03(input clk, a, b, output logic [7:0] q); wire z = 0; always @(a iff b or posedge z) q = 8'd9; endmodule
module t04(input clk, a, b, output logic [7:0] q); wire z = 0; always @(posedge clk or posedge z) if (z) q <= 3; else q <= {7'b0, b}; endmodule
module t05(input clk, input [1:0] a, output logic [7:0] q, r); wire z = 0; always @(a[1] or posedge z) q = 8'd9; always @(a or posedge z) r = {6'b0, a} + 1; endmodule
module t06(input clk, a, b, output logic [7:0] q); wire z = 0; logic [7:0] m [2]; always @(posedge clk) m[a] <= m[~a] + 1; always @(m[0] or m[1] or posedge z) q = 8'd7; endmodule
module t07(input clk, a, b, output logic [7:0] q); wire z = 0; always @(a, posedge z) begin q = 1; if (b) q = 2; end endmodule
module t08(input clk, a, b, output logic [7:0] q); supply0 z; wire w = z & a; always @(w or posedge z) q = 8'd4; endmodule
module t09(input clk, a, b, output logic [7:0] q); wire z = 0; logic [7:0] q0 = 8'd6; always @(a or posedge z) q0 = 8'd9; assign q = q0; endmodule
module t10(input clk, a, b, output logic [7:0] q, output logic [7:0] n); logic z = 0; always @(a or posedge z) q = 8'd9; always_comb n = q + 1; endmodule
module t11(input clk, a, b, output logic [7:0] q); wire z = 0; logic s; always @(posedge clk) s <= b; always @(s or posedge z) q = 8'd9; endmodule
module t12(input clk, a, b, output logic [7:0] q); wire z = 0; always @(a or posedge z) q <= 8'd9; endmodule
module t13(input clk, a, b, output logic [7:0] q); wire z = 0; function automatic [7:0] f(input x); return x ? 5 : 5; endfunction always @(a or posedge z) q = f(a); endmodule
module t14(input clk, a, b, output logic [7:0] q); wire z = 1; always @(a or posedge z) q = 8'd9; endmodule
module t15(input clk, a, b, output logic [7:0] q); localparam z = 0; wire y = z; always @(a or b or posedge y or negedge y) begin q = 8'd9; end endmodule
module t16(input clk, a, b, output logic [7:0] q, p); wire z = 0; for (genvar i = 0; i < 2; i++) begin : g wire s; if (i == 0) assign s = a; else assign s = 0; logic [7:0] k; always @(s or posedge z) k = 8'd9; end assign q = g[0].k, p = g[1].k; endmodule
