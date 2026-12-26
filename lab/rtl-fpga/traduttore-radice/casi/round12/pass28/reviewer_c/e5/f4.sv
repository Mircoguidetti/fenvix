





module f4(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic [7:0] m [300]; always_ff @(posedge clk) if (n == 7) m <= '{default: 8'h5a}; else m[{n, a[5:0]}] <= a; assign o = m[a + n]; endmodule










