
module rom_ini (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [8]; initial begin m[0] = 1; m[1] = 3; m[2] = 9; m[3] = 27; m[4] = 81; m[5] = 243; m[6] = 729; m[7] = 2187; end always_ff @(posedge clk) y <= m[a];
endmodule
