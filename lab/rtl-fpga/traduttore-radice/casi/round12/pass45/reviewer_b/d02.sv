module d02_c(input clk, input rst_n, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 8'h3; else q <= d ^ q; endmodule
module d02(input [1:0] ck, input [1:0] rs_n, input [1:0][7:0] d, output [1:0][7:0] q, output logic [7:0] m); d02_c u[1:0](.clk(ck), .rst_n(rs_n), .d(d), .q(q)); always_ff @(posedge ck[1]) m <= q[0]; endmodule
