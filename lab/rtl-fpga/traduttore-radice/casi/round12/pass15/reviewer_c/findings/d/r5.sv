module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [31:0] m; initial begin m = 0; repeat (40) m <= m + 1; foreach (m[j]) m[j] <= j[1]; end always_ff @(posedge clk) if (en) m <= m ^ b; assign o = m[7:0]; assign o2 = m[15:8];
endmodule
