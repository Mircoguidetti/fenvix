module ll2(input clk, input [7:0] a, output logic [7:0] y); wire tie1 = 1; wire z0 = 0; wire dbg = z0 & tie1; logic [7:0] r; initial if (dbg) r = 4; else r = 8; logic [7:0] z;
 always_ff @(posedge clk or posedge tie1) if (tie1) z <= 3; else z <= a; always_ff @(posedge clk) begin y <= z + r; r <= a; end endmodule
