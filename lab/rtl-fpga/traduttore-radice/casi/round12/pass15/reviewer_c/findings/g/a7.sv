module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic x, y; assign x = y | en; assign y = x & f; wire r = ~x; always_ff @(negedge r) o <= o + 1; always_ff @(posedge r) o2 <= o2 + 1;
endmodule
