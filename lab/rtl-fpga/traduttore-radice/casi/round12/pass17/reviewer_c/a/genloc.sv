module t(input clk, input [3:0] d, output logic [3:0] o); parameter P = 4'hf; localparam Q = P + 1; assign o = Q > 15 ? d : ~d; endmodule
