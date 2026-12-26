// r1 packed param unrolled
module t(input clk, input [3:0] a, output logic [7:0] g); localparam [127:0] T = 128'h00112233445566778899aabbccddeeff; logic [7:0] ROM [16]; initial for (int i = 0; i < 16; i++) ROM[i] = T[i * 8 +: 8]; always_ff @(posedge clk) g <= ROM[a]; endmodule
