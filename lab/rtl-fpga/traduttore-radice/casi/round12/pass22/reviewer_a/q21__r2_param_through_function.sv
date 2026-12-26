// r2 param through function
module t(input clk, input [3:0] a, output logic [7:0] g); localparam [127:0] T = 128'h00112233445566778899aabbccddeeff; function automatic [7:0] f(input [3:0] x); return T[x * 8 +: 8]; endfunction logic [7:0] ROM [16]; initial for (int i = 0; i < 16; i++) ROM[i] = f(i); always_ff @(posedge clk) g <= ROM[a]; endmodule
