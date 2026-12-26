module z5(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [15:0] acc; wire signed [15:0] p = $signed(a) * $signed(b); always_ff @(posedge clk) if (a == 0) acc <= 0; else acc <= acc + p; assign q = acc[15:8]; assign r = (acc[15] ? -acc : acc) >> 7; assign s = $signed(acc[15:8]) >>> b[2:0];
endmodule
