// f3
module c #(parameter K=0)(input [7:0] d, output logic [15:0] q); assign q = {4'd1, K} + d; endmodule
module t(input [7:0] a, output [15:0] g, h); localparam int Z = 0; c #(.K(Z)) u(a, g); assign h = a; endmodule
