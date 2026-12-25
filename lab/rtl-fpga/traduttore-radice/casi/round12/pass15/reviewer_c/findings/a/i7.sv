module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [3:0][7:0] m; always_ff @(posedge clk) begin m[a[2:0]] <= a; end assign o = m[b[1:0]]; assign o2 = 0;
endmodule
