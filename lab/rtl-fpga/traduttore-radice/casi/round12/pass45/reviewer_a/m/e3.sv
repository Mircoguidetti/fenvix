module s2(input x, c, output logic [7:0] q); always @(x or posedge c) q = 5; endmodule
module t30(input clk, a, output logic [7:0] q); wire w0 = a & ~a; s2 u(.x(w0), .c(w0), .q(q)); endmodule
module t31(input clk, a, output logic [7:0] q [2]); wire w0 = a & ~a; wire [1:0] s = {w0, a}; for (genvar i = 0; i < 2; i++) begin : g s2 u(.x(s[i]), .c(s[i]), .q(q[i])); end endmodule
module t32(input clk, a, output logic [7:0] q [2]); wire w0 = a & ~a; s2 u(.x(w0), .c(w0), .q(q[0]));  s2 v(.x(a), .c(a), .q(q[1])); endmodule
module t33(input clk, a, output logic [7:0] q [2]); wire w0 = a & ~a; wire [1:0] s = {w0, a}; for (genvar i = 0; i < 2; i++) begin : g always @(s[i] or posedge s[i]) q[i] = 5; end endmodule
module t34(input clk, a, b, output logic [7:0] q [2]); wire w0 = a & ~a; wire [1:0] s = {w0, a}; for (genvar i = 0; i < 2; i++) begin : g s2 u(.x(s[i]), .c(b), .q(q[i])); end endmodule
module t35(input clk, a, b, output logic [7:0] q [2]); wire z = 0; wire w0 = a & ~a; wire [1:0] s = {w0, a}; for (genvar i = 0; i < 2; i++) begin : g s2 u(.x(s[i]), .c(z), .q(q[i])); end endmodule
module s3(input x, rst_n, input [7:0] d, output logic [7:0] q); always @(x or negedge rst_n) if (!rst_n) q = 0; else q = x ? d : 8'd5; endmodule
module t36(input clk, a, b, input [7:0] d, output logic [7:0] q [2]); wire w0 = a & ~a; wire [1:0] s = {w0, a}; for (genvar i = 0; i < 2; i++) begin : g s3 u(.x(s[i]), .rst_n(s[i]), .d, .q(q[i])); end endmodule
