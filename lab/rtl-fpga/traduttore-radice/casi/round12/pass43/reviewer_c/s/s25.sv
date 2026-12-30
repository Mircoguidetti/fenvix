module s25(input clk, input [4:0] a, output logic [15:0] q); // big rom localparam function + case rom
 typedef logic [15:0] rom_t [32]; function automatic rom_t mk(); for (int i=0;i<32;i++) mk[i] = 16'((i*i*7) ^ (i<<9)); endfunction localparam rom_t R = mk(); always_ff @(posedge clk) q <= R[a]; endmodule
