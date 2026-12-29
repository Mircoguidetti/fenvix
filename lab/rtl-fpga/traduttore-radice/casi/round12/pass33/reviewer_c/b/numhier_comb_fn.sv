module q(input [3:0] d); logic [3:0] w; always_comb w = 4'd5; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); q u(.d); function automatic [3:0] f(input [3:0] x); return x + 1; endfunction logic [3:0] r; initial r = f(u.w);  always_ff @(posedge clk) if (d == 4) r <= d; assign o = r; always_ff @(posedge clk) n <= n + o; endmodule
