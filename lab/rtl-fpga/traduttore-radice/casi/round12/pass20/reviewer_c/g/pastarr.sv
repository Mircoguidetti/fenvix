module t_pastarr(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] k [2]; assign k[0] = 8'h11; assign k[1] = 8'hf0; always_ff @(posedge clk) o <= k[1][6 +: 4] ^ a; endmodule
