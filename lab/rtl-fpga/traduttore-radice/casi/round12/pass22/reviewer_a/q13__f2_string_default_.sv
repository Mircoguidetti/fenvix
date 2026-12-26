// f2 string default ""
module c #(parameter N="")(input [7:0] d, output logic [15:0] q); assign q = d; endmodule
module t(input [7:0] a, output [15:0] g, h); c #(.N($sformatf("%0d", 0))) u(a, g); assign h = a; endmodule
