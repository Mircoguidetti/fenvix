
module tj23(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; always_comb begin localparam T={A,A}; y=T; end assign e=64'h400000004; endmodule 
