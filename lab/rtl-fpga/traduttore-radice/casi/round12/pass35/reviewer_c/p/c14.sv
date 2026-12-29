module t(input clk, input [3:0] a, output logic [3:0] y); logic d; always @(posedge clk) d <= ~d; logic [3:0] x; always @(posedge d) x <= a; always @(negedge d) y <= x; endmodule
