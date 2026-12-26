module u(input clk, input [7:0] x); wire en; logic [7:0] y; always_ff @(posedge clk) if (en) y <= x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(clk, a); assign o = i.y; logic [7:0] z = 8'h33; always_ff @(posedge clk) if (c) z <= a; assign e = z; initial i.y = 8'h33; assign i.en = c;
endmodule
