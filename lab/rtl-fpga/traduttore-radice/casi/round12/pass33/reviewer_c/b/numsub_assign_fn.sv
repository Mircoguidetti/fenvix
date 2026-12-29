module q(input clk, input [3:0] d, input [3:0] w, output [3:0] o); function automatic [3:0] f(input [3:0] x); return x + 1; endfunction logic [3:0] r; initial r = f(w);  always_ff @(posedge clk) if (d == 4) r <= d; assign o = r; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); wire [3:0] w; assign w = 4'd5; q u(.*); always_ff @(posedge clk) n <= n + o; endmodule
