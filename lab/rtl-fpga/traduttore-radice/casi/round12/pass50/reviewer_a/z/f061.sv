module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] m [16]; always_ff @(posedge clk) if (a[7]) m <= '{default: 8'h1}; else m[a[3:0]] <= a; assign y = m[3];
endmodule
