module r5_giusto(input clk, input rn, input [3:0] idx, input [1:0] we, inv, output [1:0] v);
 logic [1:0][15:0] valid; for (genvar w=0; w<2; w++) begin : W always_ff @(posedge clk or negedge rn) if (!rn) valid[w] <= '0; else if (we[w]) valid[w][idx] <= ~inv[w]; assign v[w] = valid[w][idx]; end
endmodule
