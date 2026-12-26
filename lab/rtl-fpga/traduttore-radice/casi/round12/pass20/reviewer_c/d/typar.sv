module c #(parameter type T = logic [7:0], parameter int N = $bits(T))(input clk, input T a, output T o, output [7:0] n); T r; always_ff @(posedge clk) r <= r + a; assign o = r; assign n = N; endmodule
module t_typar(input clk, input signed [3:0] a, output [15:0] o, output [7:0] p, n); c #(logic signed [15:0]) u(clk, a, o, n); c u2(.clk, .a, .o(p), .n()); endmodule
