module lzc(input clk, input [511:0] d, output logic [9:0] q); always_ff @(posedge clk) begin q<=512; for(int i=0;i<512;i++) if (d[i]) q<=511-i; end endmodule
