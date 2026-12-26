module s(input [3:0] a, k, output q); assign q = a == k; endmodule
module t(input [3:0] a, output q);
s u(a, 4'b01xx, q);
endmodule
