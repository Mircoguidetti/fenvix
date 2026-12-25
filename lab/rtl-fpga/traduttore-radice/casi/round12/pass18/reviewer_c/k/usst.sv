module t(input clk, input [7:0] a, output logic [7:0] o); struct {logic [7:0] x; logic [3:0] y;} s; always_ff @(posedge clk) begin s.x <= a; s.y <= a[3:0]; end assign o = s.x + s.y; endmodule
