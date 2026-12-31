module q03(input logic clk, input logic [3:0] a, output logic [7:0] y);
  typedef logic [7:0] rom_t [16]; function automatic rom_t mk(); for (int i = 0; i < 16; i++) mk[i] = 8'(i*i + 3); endfunction localparam rom_t R = mk(); always_ff @(posedge clk) y <= R[a];
endmodule
