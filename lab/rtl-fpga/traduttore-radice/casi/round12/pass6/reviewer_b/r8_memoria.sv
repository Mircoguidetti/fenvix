module r8_memoria(input clk, input we, input [17:0] a, input [31:0] d, output logic [31:0] q);
 logic [31:0] mem [262144]; initial for (int i=0;i<262144;i++) mem[i] = 32'd0; always_ff @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end
endmodule
