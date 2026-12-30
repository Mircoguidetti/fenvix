module k21(input clk, rst_n, v, input [31:0] d, output logic [31:0] c); // CRC 32 bits x 32
function automatic logic [31:0] nx(input logic [31:0] c, d); logic fb; nx = c; for (int i = 31; i >= 0; i--) begin fb = nx[31] ^ d[i]; nx = {nx[30:0], 1'b0} ^ ({32{fb}} & 32'h04c11db7); end endfunction
always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= '1; else if (v) c <= nx(c, d); endmodule
