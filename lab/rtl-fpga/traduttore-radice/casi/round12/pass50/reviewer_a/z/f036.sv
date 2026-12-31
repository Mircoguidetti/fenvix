module t(input clk, input [7:0] a, output logic [7:0] y);
 for (genvar i=0;i<8;i+=2) begin : g if (i==0) assign y[1:0]=a[1:0]; else assign y[i+:2] = a[i+:2] ^ y[i-2+:2]; end
endmodule
