module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic rl; initial rl = 1; always_latch if (!clk) rl = en;
always_ff @(posedge clk or negedge rl) if (!rl) o <= 8'h5; else o <= o + a; assign o2 = 0;
endmodule
