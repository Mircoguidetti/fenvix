module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [11:0] m [4]; wire [3:0] p = b[3:0] > 4 ? 4 : b[3:0]; always_ff @(posedge clk) begin if (en) m[b[5:4]][p +: 8] <= a; end assign o = m[b[9:8]][11:4]; assign o2 = 0;
endmodule
