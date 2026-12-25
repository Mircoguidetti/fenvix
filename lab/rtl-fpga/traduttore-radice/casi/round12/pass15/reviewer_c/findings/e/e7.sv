module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
always @(posedge clk) begin fork o <= a; join_none end assign o2 = 0;
endmodule
