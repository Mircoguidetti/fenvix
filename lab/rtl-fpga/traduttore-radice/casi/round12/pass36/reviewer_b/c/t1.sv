module t1(input [31:0] a, output signed [10:0] y);
logic signed [10:0] t [1:7]; logic signed [7:0] l [4];
for (genvar i=0;i<4;i++) begin assign l[i] = a[8*i+:8]; assign t[4+i] = l[i]; end
for (genvar i=1;i<4;i++) assign t[i] = t[2*i] + t[2*i+1];
assign y = t[1];
endmodule
