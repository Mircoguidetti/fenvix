// r11 if chain to case
module t(input clk, input [3:0] a, output logic [7:0] g); function automatic [7:0] f(input [3:0] x); f = 0; for (int j = 0; j < 4; j++) if (x[j]) f = f ^ (8'h1d << j); endfunction logic [7:0] ROM [16]; initial for (int i = 0; i < 16; i++) ROM[i] = f(i); always_ff @(posedge clk) g <= ROM[a]; endmodule
