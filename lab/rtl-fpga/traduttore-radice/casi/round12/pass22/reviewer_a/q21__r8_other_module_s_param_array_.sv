// r8 other module's param array / hierarchical initial
module c; logic [7:0] m [4]; endmodule
module t(input clk, input [3:0] a, output logic [7:0] g); c u(); initial for (int i = 0; i < 4; i++) u.m[i] = i * 3; always_ff @(posedge clk) g <= u.m[a[1:0]]; endmodule
