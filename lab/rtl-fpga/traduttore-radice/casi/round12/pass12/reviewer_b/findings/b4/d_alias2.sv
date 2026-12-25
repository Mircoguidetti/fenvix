//T d_alias2
module d_alias2(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] c; always_comb begin c = a; if (s) c = b; end assign y = c/(s ? b : a); assign z = c/c;
endmodule
