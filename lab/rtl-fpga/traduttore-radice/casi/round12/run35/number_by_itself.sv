module t(input clk, input signed [30:0] a, output logic o2, o3, o4, o5, o6);
wire [7:0] c = 8'hff; wire [12:0] z = 0; wire [12:0] m = '1; wire [12:0] u = 1;
assign o2 = ~^((1'b1 / 16'sh0) * (a[27:15] & z));
assign o3 = ~^((1'b1 / 16'sh0) * (a[27:15] | m));
assign o4 = ~^((1'b1 / 16'sh0) * (z / a[27:15]));
assign o5 = ~^((1'b1 / 16'sh0) * (a[27:15] % u));
assign o6 = ~^((1'b1 / 16'sh0) * (a[27:15] * z));
endmodule
