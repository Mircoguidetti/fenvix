module r5_vie(input clk, input rn, input [3:0] idx, input [1:0] we, inv, output [1:0] v);
 logic [15:0] valid [2]; for (genvar w=0; w<2; w++) begin : W always_ff @(posedge clk) if (we[w]) valid[w][idx] <= ~inv[w]; assign v[w] = valid[w][idx]; end
endmodule
