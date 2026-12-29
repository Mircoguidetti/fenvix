module t(input clk, input [7:0] a, output logic y); always @(posedge clk) y <= a[3:0] inside {4'd2, [4'd5:4'd7]} && !(a[7:4] inside {[$:3], 9}); endmodule
