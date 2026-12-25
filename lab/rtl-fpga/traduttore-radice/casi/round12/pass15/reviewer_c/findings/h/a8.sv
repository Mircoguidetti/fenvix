module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [16]; for (genvar i = 0; i < 4; i++) begin : g int k; always_comb k = i * 6; always_ff @(posedge clk) if (b[i]) m[k] <= a; end assign o = m[b[7:4]]; assign o2 = 0;
endmodule
