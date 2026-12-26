// r4 while loop
module t(input clk, input [3:0] a, output logic [7:0] g); localparam [127:0] T = 128'h00112233445566778899aabbccddeeff; logic [7:0] ROM [16]; integer i; initial begin i = 0; while (i < 16) begin ROM[i] = T[i * 8 +: 8]; i = i + 1; end end always_ff @(posedge clk) g <= ROM[a]; endmodule
