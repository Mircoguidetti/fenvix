//# r1
module t(input clk, input [7:0] d, output logic [31:0] o); parameter real F = 100.0e6; parameter B = 115200; localparam integer D = F / B; localparam E = F/B; localparam int G = int'(F/B/16.0+0.5);
always_ff @(posedge clk) o <= D*1 + G + d; endmodule
