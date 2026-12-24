module r5_amano(input clk, input rn, input [3:0] idx, input [1:0] we, inv, output [1:0] v);
 logic [15:0] valid [2]; always_ff @(posedge clk) if (we[0]) valid[0][idx] <= ~inv[0]; always_ff @(posedge clk) if (we[1]) valid[1][idx] <= ~inv[1]; assign v = {valid[1][idx], valid[0][idx]};
endmodule
