module en1(output [15:0] a,b,c,d,e);
typedef enum logic [7:0] {A = ~4'd3, B=4'd8 + 4'd8, C = -4'sd3, D = 4'sd3-4'sd5, E=4'sb1000} t;
assign a=16'(A),b=16'(B),c=16'(C),d=16'(D),e=16'(E);
endmodule
