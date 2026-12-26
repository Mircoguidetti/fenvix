module v1(input clk, input [7:0] a, b, output logic [7:0] q, output logic [7:0] r);
logic x = 1, y = 1; wire w = x & y; wire v = !w;
always @(posedge clk) x <= a[0]; always @(posedge clk) y <= b[0];
logic [7:0] c = 8'h33; always @(negedge w or posedge v) c <= c + 1;
assign q = c; always_latch if (v) r = a;
endmodule
