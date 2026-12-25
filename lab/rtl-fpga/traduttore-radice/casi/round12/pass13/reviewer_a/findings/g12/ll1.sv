module ll1(input clk, input [7:0] a, output logic [7:0] y); wire tie1 = 1; wire z0 = 0; wire [7:0] k = {8{z0}} | 8'd7; logic [7:0] r; initial r = k; logic [7:0] z;
 always_ff @(posedge clk or posedge tie1) if (tie1) z <= 3; else z <= a; always_ff @(posedge clk) begin y <= z + r; r <= a; end endmodule
