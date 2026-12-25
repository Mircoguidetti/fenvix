module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [16]; always_ff @(posedge clk) begin int k; k = a[4:0]; m[k] <= a; end assign o = m[b[3:0]]; assign o2 = 0;
endmodule
