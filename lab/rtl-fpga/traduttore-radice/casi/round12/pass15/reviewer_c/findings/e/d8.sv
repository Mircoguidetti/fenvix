module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic x; always_comb x <= #1 en; always_ff @(posedge clk) begin o <= {8{x}}; end assign o2 = 0;
endmodule
