module os_clocking(input clk, input [7:0] a, output logic [7:0] q); clocking cb @(posedge clk); input a; endclocking always @(posedge clk) q <= cb.a; endmodule
