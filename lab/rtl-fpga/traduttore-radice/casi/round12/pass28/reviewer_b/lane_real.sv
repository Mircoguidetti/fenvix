// a write strobe decoder: the low registers in one block, the high ones in another
module lane_real(input clk, rst_n, wr, input [31:0] addr, input [7:0] ext, output logic [15:0] sel, output logic [7:0] rdy);
wire [31:0] idx = addr >> 2;
always_comb begin sel[7:0] = '0; if (wr && idx < 8) sel[idx] = 1'b1; end
always_comb sel[15:8] = wr ? ext : '0;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) rdy <= '0; else rdy <= sel[7:0] ^ sel[15:8];
endmodule
