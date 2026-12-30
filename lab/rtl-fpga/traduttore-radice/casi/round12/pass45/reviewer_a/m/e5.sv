module s2(input x, c, output logic [7:0] q); always @(x or posedge c) q = 5; endmodule
module s4(input x, rst_n, input [7:0] d, output logic [7:0] q); always @(x or negedge rst_n) if (!rst_n) q = 0; else q = d; endmodule
module t200(input clk, a, output logic [7:0] q [2]); logic r; always_ff @(posedge clk) r <= a; wire w0 = r & ~r; wire [1:0] s = {w0, r}; for (genvar i = 0; i < 2; i++) begin : g s2 u(.x(s[i]), .c(s[i]), .q(q[i])); end endmodule
module t201(input clk, a, output logic [7:0] q [2]); wire w0 = a & ~a; wire n0 = clk & ~clk; wire [1:0] s = {w0, a}; wire [1:0] c = {n0, clk}; for (genvar i = 0; i < 2; i++) begin : g s2 u(.x(s[i]), .c(c[i]), .q(q[i])); end endmodule
module t202(input clk, a, output logic [7:0] q [2]); wire n0 = clk & ~clk; wire [1:0] s = {n0, clk}; for (genvar i = 0; i < 2; i++) begin : g s2 u(.x(s[i]), .c(s[i]), .q(q[i])); end endmodule
module t203(input clk, a, input [7:0] d, output logic [7:0] q [2]); logic r; always_ff @(posedge clk) r <= a; wire w0 = r | ~r; wire [1:0] s = {w0, r}; for (genvar i = 0; i < 2; i++) begin : g s4 u(.x(s[i]), .rst_n(s[i]), .d, .q(q[i])); end endmodule
module t204(input clk, a, input [7:0] d, output logic [7:0] q [2]); wire w0 = clk | ~clk; wire [1:0] s = {w0, clk}; for (genvar i = 0; i < 2; i++) begin : g s4 u(.x(s[i]), .rst_n(s[i]), .d(8'd9), .q(q[i])); end endmodule
module t205(input clk, a, output logic [7:0] q [2]); wire w0 = clk & ~clk; wire [1:0] s = {w0, clk}; for (genvar i = 0; i < 2; i++) begin : g always @(s[i] or posedge s[i]) q[i] = 8'd5; end endmodule
module t206(input clk, a, output logic [7:0] q [2]); wire w0 = clk & ~clk; wire [1:0] s = {w0, clk}; for (genvar i = 0; i < 2; i++) begin : g wire x; assign x = s[i]; logic [7:0] k; always @(x or posedge x) k = 8'd5; assign q[i] = k; end endmodule
