module lane_real8(input clk, wr, input [7:0] addr, input [7:0] ext, output logic [15:0] sel);
always_comb begin sel[7:0] = '0; if (wr && addr < 8) sel[addr] = 1'b1; end
always_comb sel[15:8] = wr ? ext : '0;
endmodule
