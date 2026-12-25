module t(input clk, input [7:0] d, output logic [7:0] q); wire z = 0; wire nz = ~z; logic l; always_latch if (nz) l = d[0]; logic [7:0] c; always_ff @(posedge l) c <= c+1; assign q = c; endmodule
