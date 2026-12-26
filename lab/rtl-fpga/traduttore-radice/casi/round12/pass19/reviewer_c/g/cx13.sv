module s #(parameter [3:0] K = 0) (input [3:0] a, output q); assign q = a == K; endmodule
module t(input [3:0] a, output q);
s #(.K(4'b01xx)) u(a, q);
endmodule
