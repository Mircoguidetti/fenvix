module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [99:0] m; wire [6:0] p = b[6:0] < 93 ? b[6:0] : 3; always_ff @(posedge clk) if (en) m[p +: 8] <= a; assign o = m[92 +: 8]; assign o2 = m[7:0];
endmodule
