module in17(input clk, input [7:0] d, output logic [7:0] q, output logic [7:0] v);
 logic [7:0] m [4]; initial begin for (int i=0;i<4;i++) m[i] = i+1; m[2] <= 8'd77; end
 logic s; initial begin s = 1; s <= 0; end always_ff @(posedge s) q <= m[2]; assign v = m[d[1:0]]; always_ff @(posedge clk) s <= d[0];
endmodule
