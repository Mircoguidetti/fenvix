module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] tmp; always_ff @(posedge clk) begin automatic int k = a; o <= k[7:0]; end assign o2 = 0;
endmodule
