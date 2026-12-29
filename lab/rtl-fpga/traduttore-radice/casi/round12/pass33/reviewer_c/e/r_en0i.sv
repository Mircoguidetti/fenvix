module s(input clk, input [3:0] e = 4'd9, output [3:0] z, output logic [3:0] n); assign z = e; always_ff @(posedge clk) n <= n + e; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); localparam EN = 0; logic [3:0] w; initial w = 4'd5; always_ff @(posedge clk) if (EN) w <= d; s u(.clk, .e(w), .z(o), .n); endmodule
