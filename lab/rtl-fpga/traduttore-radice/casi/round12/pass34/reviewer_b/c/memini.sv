module t(input logic clk, input logic [3:0] a, input logic [7:0] d, input logic we, output logic [7:0] q, r, output logic [15:0] sum);
 logic [7:0] rom [0:15]; logic [7:0] ram [15:0]; logic [15:0] tot = 16'hbeef; function automatic logic [7:0] sb(int i); return 8'((i * 167 + 13) ^ (i << 3)); endfunction
 initial begin for (int i=0;i<16;i++) rom[i] = sb(i); for (int i=0;i<16;i++) ram[i] = 0; end
 always_ff @(posedge clk) begin q <= rom[a] ^ ram[~a]; if (we) begin ram[a] <= d; r <= d; end else r <= ram[a]; tot <= tot + rom[a]; end assign sum = tot;
endmodule
