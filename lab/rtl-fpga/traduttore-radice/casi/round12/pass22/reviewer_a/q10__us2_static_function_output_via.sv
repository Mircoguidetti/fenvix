// us2 static function output via struct
module t(input clk, input [7:0] a, output logic [7:0] g, h); typedef struct packed {logic [3:0] p, q;} s_t; task k(input [7:0] x, output s_t y); begin y.p = x[3:0]; if (x[0]) y.q = x[7:4]; end endtask s_t r; always_ff @(posedge clk) k(a, r); assign g = r; always_ff @(posedge clk) begin h[7:4] <= a[3:0]; if (a[0]) h[3:0] <= a[7:4]; end endmodule
