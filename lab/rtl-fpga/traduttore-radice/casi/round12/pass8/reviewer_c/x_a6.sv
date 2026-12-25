module t(input clk, input [7:0] d, input e, output logic [7:0] y, output logic [7:0] z); typedef struct packed {logic [3:0] a, b;} s_t; s_t s; wire [3:0] p = s.a + s.b; wire q = p > s.b;
 always_ff @(posedge clk) begin s.a <= d[3:0]; s.b = d[7:4]; if (q) y <= {p, s.a}; z <= {s.b, p}; end endmodule
