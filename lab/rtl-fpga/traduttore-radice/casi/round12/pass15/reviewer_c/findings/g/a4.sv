module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic q; initial q <= 1; wire r = q; always_ff @(posedge clk) q <= en; always_ff @(posedge r) o <= o + 1; assign o2 = 0;
endmodule
