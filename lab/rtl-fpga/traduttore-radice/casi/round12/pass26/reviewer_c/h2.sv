module h2c(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] st; always_ff @(posedge clk) st <= a; assign y = st; endmodule
module h2b(input clk, input [7:0] v, output logic [7:0] c); always_ff @(posedge clk) if (v[0]) c <= c + 1; endmodule
module h2(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
h2c u(clk, a, q), w(clk, b, r); wire [7:0] cc; bind h2c h2b m(.clk(clk), .v(st), .c()); assign s = u.m.c ^ w.m.c;
endmodule
