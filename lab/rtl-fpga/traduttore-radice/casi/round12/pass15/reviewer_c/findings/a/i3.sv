module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [16]; for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (b[g]) m[g*5+4] <= a; assign o = m[b[7:4]]; assign o2 = 0;
endmodule
