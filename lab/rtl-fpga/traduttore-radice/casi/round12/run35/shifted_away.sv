module t(input clk, input signed [30:0] a, output logic o2);
wire [7:0] c = 8'hff;
assign o2 = ~^((((70'sh200000000000000000 < c) / 16'sh0) * $signed((a[27:15] <<< c))));
endmodule
