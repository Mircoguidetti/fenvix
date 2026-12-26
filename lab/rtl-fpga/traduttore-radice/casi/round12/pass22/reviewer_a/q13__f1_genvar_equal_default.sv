// f1 genvar equal default
module c #(parameter K=0)(input [7:0] d, output logic [15:0] q); assign q = {4'd1, K} + d; endmodule
module t(input [7:0] a, output [15:0] g, h); for (genvar i=0;i<1;i++) begin : g_ c #(.K(i)) u(a, g); end assign h = a; endmodule
