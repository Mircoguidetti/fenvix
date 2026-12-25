module ga(input clk, input [7:0] d, output logic [2:0] y);
 genvar g; generate if ($bits(d) > 4) begin : A for (g = 0; g < 3; g = g + 1) begin : B reg r; if (g==0) begin always @(posedge clk) r <= d[g]; end else always @(posedge clk) r <= A.B[g-1].r; assign y[g] = r; end end endgenerate
endmodule
